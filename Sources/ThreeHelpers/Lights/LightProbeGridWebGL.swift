import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// Errors thrown by `LightProbeGridWebGL` baking.
public enum LightProbeGridWebGLError: Error, Sendable {
    /// Probe start, count, or range is outside the grid.
    case invalidProbeRange
    /// Pass or bounce counts are not non-negative integers.
    case invalidPassCount
    /// A ranged bake uses bounces instead of the pass parameter.
    case rangedBounce
    /// An indirect pass did not begin at probe zero.
    case indirectPassStart
    /// Cubemap render failed.
    case renderFailed
}

/// A volumetric grid of L2 spherical-harmonic irradiance probes.
///
/// ```js
/// const grid = new LightProbeGridWebGL( 4, 4, 4 );
/// await grid.bake( renderer, scene );
/// ```
///
/// ```swift
/// let grid = LightProbeGridWebGL(width: 4, height: 4, depth: 4)
/// try grid.bake(renderer: renderer, scene: scene)
/// ```
@MainActor
public final class LightProbeGridWebGL: LightProbeGrid {
    public static let atlasPadding = 1
    public static let atlasSubVolumes = 7

    private var bouncePass = -1
    private var bakeScale: CGFloat = 1
    private var atlasValues: [CGFloat] = []
    private var atlasWidth = 0
    private var atlasHeight = 0
    private var atlasDepth = 0

    public required init() {
        super.init()
        type = "LightProbeGridWebGL"
    }

    public override init(
        width: CGFloat = 1,
        height: CGFloat = 1,
        depth: CGFloat = 1,
        widthProbes: Int? = nil,
        heightProbes: Int? = nil,
        depthProbes: Int? = nil,
    ) {
        super.init(
            width: width,
            height: height,
            depth: depth,
            widthProbes: widthProbes,
            heightProbes: heightProbes,
            depthProbes: depthProbes,
        )
        type = "LightProbeGridWebGL"
    }

    /// Bakes probes by rendering cubemaps at probe positions and projecting them to L2 SH.
    ///
    /// Options accepts `cubemapSize`, `near`, `far`, `bounces`, `start`, `count`, and `pass`.
    @discardableResult
    public func bake(
        renderer: MetalRenderer,
        scene: Scene,
        options: [String: Any] = [:],
    ) throws -> LightProbeGridWebGL {
        let nx = max(1, Int(resolution.x.rounded()))
        let ny = max(1, Int(resolution.y.rounded()))
        let nz = max(1, Int(resolution.z.rounded()))
        let totalProbes = nx * ny * nz
        let bounces = intOption(options, "bounces", 0)
        let start = intOption(options, "start", 0)
        let count = intOption(options, "count", totalProbes - start)
        let firstPass = intOption(options, "pass", 0)
        let end = start + count
        guard start >= 0, count >= 0, end <= totalProbes else { throw LightProbeGridWebGLError.invalidProbeRange }
        guard bounces >= 0, firstPass >= 0 else { throw LightProbeGridWebGLError.invalidPassCount }
        guard bounces == 0 || count == totalProbes else { throw LightProbeGridWebGLError.rangedBounce }
        if count == 0 { return self }
        guard !(firstPass > 0 && start > 0 && bouncePass != firstPass) else {
            throw LightProbeGridWebGLError.indirectPassStart
        }

        let cubemapSize = max(1, intOption(options, "cubemapSize", 8))
        let near = floatOption(options, "near", 0.1)
        let far = floatOption(options, "far", 100)
        ensureTextures(nx: nx, ny: ny, nz: nz)
        updateBoundingBox()

        let previousTarget = renderer.renderTarget
        let previousAutoClear = renderer.autoClear
        let previousVisible = visible
        let previousTexture = texture
        var faceTarget: MetalRenderTarget?
        defer {
            renderer.setRenderTarget(previousTarget)
            renderer.autoClear = previousAutoClear
            visible = previousVisible
            texture = previousTexture
            faceTarget?.dispose()
        }
        let target = try MetalRenderTarget(
            width: cubemapSize,
            height: cubemapSize,
            pixelFormat: .rgba8Unorm,
            depthFormat: .depth32Float,
        )
        faceTarget = target

        visible = true
        scene.updateMatrixWorld(true)
        for pass in firstPass...(firstPass + bounces) {
            if pass == 0 {
                if start == 0 { bouncePass = -1 }
            } else if start == 0 {
                bouncePass = pass
            }
            for probeIndex in start..<end {
                let ix = probeIndex % nx
                let iz = (probeIndex / nx) % nz
                let iy = probeIndex / (nx * nz)
                var position = Vector3()
                getProbePosition(ix, iy, iz, target: &position)
                position.applyMatrix4(matrixWorld)
                if renderer.renderTarget !== target {
                    // Keep explicit target selection below.
                }
                let sh = try captureSH(
                    renderer: renderer,
                    scene: scene,
                    position: position,
                    cubemapSize: cubemapSize,
                    near: near,
                    far: far,
                    target: target,
                )
                writeProbe(ix: ix, iy: iy, iz: iz, nx: nx, ny: ny, nz: nz, sh: sh)
            }
            if start == 0 && end == totalProbes {
                fillPadding(nx: nx, ny: ny, nz: nz)
            }
        }
        publishAtlas()
        renderer.setRenderTarget(previousTarget)
        return self
    }

    public override func dispose() {
        super.dispose()
        atlasValues = []
        bouncePass = -1
    }

    private func intOption(_ options: [String: Any], _ key: String, _ defaultValue: Int) -> Int {
        if let value = options[key] as? Int { return value }
        if let value = options[key] as? Double, value.isFinite { return Int(value) }
        if let value = options[key] as? NSNumber { return value.intValue }
        return defaultValue
    }

    private func floatOption(_ options: [String: Any], _ key: String, _ defaultValue: CGFloat) -> CGFloat {
        if let value = options[key] as? CGFloat { return value }
        if let value = options[key] as? Double { return CGFloat(value) }
        if let value = options[key] as? NSNumber { return value.doubleValue }
        return defaultValue
    }

    private func ensureTextures(nx: Int, ny: Int, nz: Int) {
        let depth = Self.atlasSubVolumes * (nz + 2 * Self.atlasPadding)
        if texture != nil && atlasWidth == nx && atlasHeight == ny && atlasDepth == depth { return }
        atlasWidth = nx
        atlasHeight = ny
        atlasDepth = depth
        atlasValues = [CGFloat](repeating: 0, count: nx * ny * depth * 4)
        let data = TypedArray.float32(atlasValues)
        let created = Data3DTexture(data, nx, ny, depth)
        created.format = RGBAFormat
        created.type = FloatType
        created.minFilter = LinearFilter
        created.magFilter = LinearFilter
        created.generateMipmaps = false
        created.wrapR = ClampToEdgeWrapping
        created.needsUpdate = true
        texture = created
    }

    private func publishAtlas() {
        guard let created = texture as? Data3DTexture else { return }
        created.image = .typedArray(
            TypedArray.float32(atlasValues),
            width: atlasWidth,
            height: atlasHeight,
            depth: atlasDepth,
        )
        created.needsUpdate = true
    }

    private func captureSH(
        renderer: MetalRenderer,
        scene: Scene,
        position: Vector3,
        cubemapSize: Int,
        near: CGFloat,
        far: CGFloat,
        target: MetalRenderTarget,
    ) throws -> [CGFloat] {
        var accum = [CGFloat](repeating: 0, count: 27)
        let pixelCount = cubemapSize * cubemapSize
        let faceDirections: [(Vector3, Vector3, Vector3)] = [
            (Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 1, 0)),
            (Vector3(0, 1, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
            (Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(0, 0, -1)),
            (Vector3(0, 0, 1), Vector3(0, -1, 0), Vector3(0, 0, 1)),
            (Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)),
            (Vector3(0, 1, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)),
        ]
        let tanHalf = tan(CGFloat.pi / 4)
        for (forward, up, _) in faceDirections {
            let camera = PerspectiveCamera(90, 1, near, far)
            camera.position.copy(position)
            camera.up.copy(up)
            camera.lookAt(position.x + forward.x, position.y + forward.y, position.z + forward.z)
            camera.updateMatrixWorld()
            renderer.setRenderTarget(target)
            renderer.autoClear = true
            renderer.render(scene, camera)
            let readback = try renderer.readRenderTargetPixels(target)
            var right = Vector3(1, 0, 0)
            right.applyQuaternion(camera.quaternion)
            var camUp = Vector3(0, 1, 0)
            camUp.applyQuaternion(camera.quaternion)
            var camForward = Vector3(0, 0, -1)
            camForward.applyQuaternion(camera.quaternion)
            for iy in 0..<cubemapSize {
                let ndcY = 1 - (CGFloat(iy) + 0.5) / CGFloat(cubemapSize) * 2
                for ix in 0..<cubemapSize {
                    let ndcX = (CGFloat(ix) + 0.5) / CGFloat(cubemapSize) * 2 - 1
                    let pixelOffset = (iy * cubemapSize + ix) * 4
                    guard pixelOffset + 2 < readback.pixels.count else { continue }
                    let r = CGFloat(readback.pixels[pixelOffset]) / 255
                    let g = CGFloat(readback.pixels[pixelOffset + 1]) / 255
                    let b = CGFloat(readback.pixels[pixelOffset + 2]) / 255
                    var dir = Vector3(
                        camForward.x + right.x * ndcX * tanHalf + camUp.x * ndcY * tanHalf,
                        camForward.y + right.y * ndcX * tanHalf + camUp.y * ndcY * tanHalf,
                        camForward.z + right.z * ndcX * tanHalf + camUp.z * ndcY * tanHalf,
                    )
                    dir.normalize()
                    let d = dir
                    addBasis(&accum, index: 0, r: r * 0.282095, g: g * 0.282095, b: b * 0.282095)
                    addBasis(&accum, index: 1, r: r * 0.488603 * d.y, g: g * 0.488603 * d.y, b: b * 0.488603 * d.y)
                    addBasis(&accum, index: 2, r: r * 0.488603 * d.z, g: g * 0.488603 * d.z, b: b * 0.488603 * d.z)
                    addBasis(&accum, index: 3, r: r * 0.488603 * d.x, g: g * 0.488603 * d.x, b: b * 0.488603 * d.x)
                    addBasis(
                        &accum,
                        index: 4,
                        r: r * 1.092548 * d.x * d.y,
                        g: g * 1.092548 * d.x * d.y,
                        b: b * 1.092548 * d.x * d.y,
                    )
                    addBasis(
                        &accum,
                        index: 5,
                        r: r * 1.092548 * d.y * d.z,
                        g: g * 1.092548 * d.y * d.z,
                        b: b * 1.092548 * d.y * d.z,
                    )
                    addBasis(
                        &accum,
                        index: 6,
                        r: r * 0.315392 * (3 * d.z * d.z - 1),
                        g: g * 0.315392 * (3 * d.z * d.z - 1),
                        b: b * 0.315392 * (3 * d.z * d.z - 1),
                    )
                    addBasis(
                        &accum,
                        index: 7,
                        r: r * 1.092548 * d.x * d.z,
                        g: g * 1.092548 * d.x * d.z,
                        b: b * 1.092548 * d.x * d.z,
                    )
                    addBasis(
                        &accum,
                        index: 8,
                        r: r * 0.546274 * (d.x * d.x - d.y * d.y),
                        g: g * 0.546274 * (d.x * d.x - d.y * d.y),
                        b: b * 0.546274 * (d.x * d.x - d.y * d.y),
                    )
                }
            }
        }
        let totalWeight = CGFloat(6 * pixelCount)
        let norm = 4 * CGFloat.pi / totalWeight
        for i in 0..<accum.count { accum[i] *= norm }
        return accum
    }

    private func addBasis(_ accum: inout [CGFloat], index: Int, r: CGFloat, g: CGFloat, b: CGFloat) {
        let offset = index * 3
        accum[offset] += r
        accum[offset + 1] += g
        accum[offset + 2] += b
    }

    private func writeProbe(ix: Int, iy: Int, iz: Int, nx: Int, ny: Int, nz: Int, sh: [CGFloat]) {
        let values: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (sh[0], sh[1], sh[2], sh[3]),
            (sh[4], sh[5], sh[6], sh[7]),
            (sh[8], sh[9], sh[10], sh[11]),
            (sh[12], sh[13], sh[14], sh[15]),
            (sh[16], sh[17], sh[18], sh[19]),
            (sh[20], sh[21], sh[22], sh[23]),
            (sh[24], sh[25], sh[26], 0),
        ]
        for subVolume in 0..<Self.atlasSubVolumes {
            let slice = subVolume * (nz + 2 * Self.atlasPadding) + Self.atlasPadding + iz
            let offset = ((slice * ny + iy) * nx + ix) * 4
            guard offset + 3 < atlasValues.count else { continue }
            atlasValues[offset] = values[subVolume].0
            atlasValues[offset + 1] = values[subVolume].1
            atlasValues[offset + 2] = values[subVolume].2
            atlasValues[offset + 3] = values[subVolume].3
        }
    }

    private func fillPadding(nx: Int, ny: Int, nz: Int) {
        for subVolume in 0..<Self.atlasSubVolumes {
            let baseSlice = subVolume * (nz + 2 * Self.atlasPadding)
            let firstDataSlice = baseSlice + Self.atlasPadding
            let lastDataSlice = firstDataSlice + nz - 1
            for iy in 0..<ny {
                for ix in 0..<nx {
                    let first = ((firstDataSlice * ny + iy) * nx + ix) * 4
                    let last = ((lastDataSlice * ny + iy) * nx + ix) * 4
                    let low = ((baseSlice * ny + iy) * nx + ix) * 4
                    let high = ((baseSlice + nz + Self.atlasPadding) * ny + iy) * 4
                    for c in 0..<4 {
                        if first + c < atlasValues.count && low + c < atlasValues.count {
                            atlasValues[low + c] = atlasValues[first + c]
                        }
                        if last + c < atlasValues.count && high + c < atlasValues.count {
                            atlasValues[high + c] = atlasValues[last + c]
                        }
                    }
                }
            }
        }
    }
}
