import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Creates the standard foliage material used by generated forests.
@MainActor
public func createForestMaterial(
    from: CGFloat = 300,
    to: CGFloat = 620,
    cameraPosition: Vector3 = Vector3(0, 0, 0),
) -> MeshStandardMaterial {
    let material = MeshStandardMaterial()
    material.metalness = 0
    material.roughness = 0.88
    material.color = Color(0x3f5827)
    return material
}

/// A procedural forest generator that instances tree canopies over a terrain.
///
/// ```js
/// const forest = new ForestGenerator( { count: 5000 } ).build( terrain );
/// ```
///
/// ```swift
/// let forest = ForestGenerator(count: 5000).build(terrain: terrain)
/// ```
@MainActor
public final class ForestGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: CGFloat = 1
        public var count: Int = 500000
        public var detail: Int = 0
        public var radius: CGFloat = 1.3
        public var height: CGFloat = 4
        public var distortion: CGFloat = 0.5
        public var sink: CGFloat = 0.4
        public var altitudeMin: CGFloat = 0.12
        public var altitudeMax: CGFloat = 0.46
        public var minSlope: CGFloat = 0.55
        public var densityFrequency: CGFloat = 0.012
        public var minScale: CGFloat = 0.7
        public var maxScale: CGFloat = 1.8
        public var from: CGFloat = 300
        public var to: CGFloat = 620
        public var castShadow: Bool = false

        public init() {}
    }

    public static let defaults = Options()
    public var parameters = Options()
    public var from: CGFloat
    public var to: CGFloat
    private var cameraPosition = Vector3()
    public var material: Material
    public var mesh: InstancedMesh?
    public var group: Group?

    public init(parameters: Options = Options()) {
        self.parameters = parameters
        from = parameters.from
        to = parameters.to
        material = createForestMaterial(from: parameters.from, to: parameters.to)
    }

    @discardableResult public func setSeed(_ value: CGFloat) -> ForestGenerator {
        parameters.seed = value
        return self
    }
    @discardableResult public func setCount(_ value: Int) -> ForestGenerator {
        parameters.count = value
        return self
    }
    @discardableResult public func setDetail(_ value: Int) -> ForestGenerator {
        parameters.detail = value
        return self
    }
    @discardableResult public func setRadius(_ value: CGFloat) -> ForestGenerator {
        parameters.radius = value
        return self
    }
    @discardableResult public func setHeight(_ value: CGFloat) -> ForestGenerator {
        parameters.height = value
        return self
    }
    @discardableResult public func setDistortion(_ value: CGFloat) -> ForestGenerator {
        parameters.distortion = value
        return self
    }
    @discardableResult public func setSink(_ value: CGFloat) -> ForestGenerator {
        parameters.sink = value
        return self
    }
    @discardableResult public func setAltitudeMin(_ value: CGFloat) -> ForestGenerator {
        parameters.altitudeMin = value
        return self
    }
    @discardableResult public func setAltitudeMax(_ value: CGFloat) -> ForestGenerator {
        parameters.altitudeMax = value
        return self
    }
    @discardableResult public func setMinSlope(_ value: CGFloat) -> ForestGenerator {
        parameters.minSlope = value
        return self
    }
    @discardableResult public func setDensityFrequency(_ value: CGFloat) -> ForestGenerator {
        parameters.densityFrequency = value
        return self
    }
    @discardableResult public func setMinScale(_ value: CGFloat) -> ForestGenerator {
        parameters.minScale = value
        return self
    }
    @discardableResult public func setMaxScale(_ value: CGFloat) -> ForestGenerator {
        parameters.maxScale = value
        return self
    }
    @discardableResult public func setFrom(_ value: CGFloat) -> ForestGenerator {
        parameters.from = value
        from = value
        return self
    }
    @discardableResult public func setTo(_ value: CGFloat) -> ForestGenerator {
        parameters.to = value
        to = value
        return self
    }
    @discardableResult public func setCastShadow(_ value: Bool) -> ForestGenerator {
        parameters.castShadow = value
        return self
    }

    /// Rebuilds the forest on the given terrain and returns its group.
    @discardableResult
    public func build(terrain: TerrainGenerator) -> Group {
        dispose()
        let p = parameters
        let geometry = ForestGenerator.blobGeometry(p)
        let size = terrain.parameters.size
        let lowY = terrain.minY
        let span = max(terrain.maxY - terrain.minY, 0.0001)
        let random = ForestGenerator.makeRandom(UInt32(bitPattern: Int32(p.seed)))
        let perlin = ImprovedNoise()
        let dOffX = random() * 256
        let dOffZ = random() * 256
        let dSlice = random() * 256
        func densityAt(_ x: CGFloat, _ z: CGFloat) -> CGFloat {
            let value = perlin.noise(x * p.densityFrequency + dOffX, z * p.densityFrequency + dOffZ, dSlice)
            return ForestGenerator.smoothBlend(-0.12, 0.22, value)
        }
        let mesh = InstancedMesh(geometry, material, p.count)
        mesh.castShadow = p.castShadow
        mesh.receiveShadow = p.castShadow
        var cullData = [CGFloat](repeating: 0, count: p.count * 4)
        let cullRandom = ForestGenerator.makeRandom(UInt32(bitPattern: Int32(p.seed)) ^ 0x9e37_79b9)
        var regionData = [CGFloat](repeating: 0, count: p.count)
        let rOffX = cullRandom() * 256
        let rOffZ = cullRandom() * 256
        let rSlice = cullRandom() * 256
        let dummy = Object3D()
        var placed = 0
        var attempts = 0
        let maxAttempts = p.count * 14
        while placed < p.count && attempts < maxAttempts {
            attempts += 1
            let x = (random() - 0.5) * size
            let z = (random() - 0.5) * size
            let y = terrain.sampleHeight(x, z)
            let altitude = (y - lowY) / span
            if altitude < p.altitudeMin || altitude > p.altitudeMax { continue }
            if terrain.sampleSlope(x, z) < p.minSlope { continue }
            var density = densityAt(x, z)
            density *= ForestGenerator.smoothBlend(p.altitudeMax, p.altitudeMax - 0.14, altitude)
            if random() >= density { continue }
            dummy.position.set(x, y - p.sink, z)
            dummy.rotation.set((random() - 0.5) * 0.12, random() * CGFloat.pi * 2, (random() - 0.5) * 0.12)
            let s = p.minScale + random() * random() * (p.maxScale - p.minScale)
            dummy.scale.set(s * (0.85 + random() * 0.3), s, s * (0.85 + random() * 0.3))
            dummy.updateMatrix()
            mesh.setMatrixAt(placed, dummy.matrix)
            let c = placed * 4
            cullData[c] = x
            cullData[c + 1] = dummy.position.y
            cullData[c + 2] = z
            cullData[c + 3] = cullRandom()
            regionData[placed] = min(1, max(0, perlin.noise(x * 0.02 + rOffX, z * 0.02 + rOffZ, rSlice) * 0.6 + 0.5))
            placed += 1
        }
        mesh.count = placed
        mesh.instanceMatrix.needsUpdate = true
        geometry.setAttribute("cull", InstancedBufferAttribute(TypedArray(cullData, kind: .float32), 4))
        geometry.setAttribute("region", InstancedBufferAttribute(TypedArray(regionData, kind: .float32), 1))
        let group = Group()
        group.name = "Forest"
        group.add(mesh)
        self.mesh = mesh
        self.group = group
        return group
    }

    /// Updates the camera position used for distance-aware foliage shading.
    public func setCameraPosition(_ position: Vector3) {
        cameraPosition.copy(position)
    }

    /// Releases the generated instance mesh and geometry.
    public func dispose() {
        if let mesh {
            mesh.dispose()
            mesh.geometry.dispose()
        }
        mesh = nil
        group = nil
    }

    private static func smoothBlend(_ edge0: CGFloat, _ edge1: CGFloat, _ x: CGFloat) -> CGFloat {
        let t = max(0, min(1, (x - edge0) / (edge1 - edge0)))
        return t * t * (3 - 2 * t)
    }

    private static func blobNoise(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
        sin(x * 3.1) * sin(y * 2.7 + 1.3) * sin(z * 3.5 + 2.1)
    }

    private static func blobGeometry(_ p: Options) -> BufferGeometry {
        var geometry: BufferGeometry = IcosahedronGeometry(1, p.detail)
        geometry.deleteAttribute("uv")
        geometry.deleteAttribute("normal")
        geometry = BufferGeometryUtils.mergeVertices(geometry)
        guard let position = geometry.attributes["position"] as? BufferAttribute else { return geometry }
        let count = position.count
        var normals: [CGFloat] = []
        var ao: [CGFloat] = []
        normals.reserveCapacity(count * 3)
        ao.reserveCapacity(count)
        for i in 0..<count {
            let ux = position.getX(i)
            let uy = position.getY(i)
            let uz = position.getZ(i)
            let h = (uy + 1) / 2
            let taper = 1 - 0.62 * h
            let lump = 1 + p.distortion * blobNoise(ux, uy, uz)
            let r = taper * lump
            position.setXYZ(i, ux * r * p.radius, h * p.height, uz * r * p.radius)
            let inv = 1 / sqrt(ux * ux + 0.55 * 0.55 + uz * uz)
            normals.append(ux * inv)
            normals.append(0.55 * inv)
            normals.append(uz * inv)
            ao.append(h)
        }
        position.needsUpdate = true
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        geometry.setAttribute("ao", Float32BufferAttribute(ao, 1))
        geometry.computeBoundingSphere()
        return geometry
    }

    private static func makeRandom(_ seed: UInt32) -> () -> CGFloat {
        var s = seed == 0 ? UInt32(1) : seed
        return {
            s = s &+ 0x6D2B_79F5
            var t = (s ^ (s >> 15)) &* (s | 1)
            t = (t &+ ((t ^ (t >> 7)) &* (t | 61))) ^ t
            return CGFloat((t ^ (t >> 14)) >> 0) / 4_294_967_296
        }
    }
}
