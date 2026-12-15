import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A procedural fractal terrain generator with thermal erosion and height sampling.
///
/// ```js
/// const terrain = new TerrainGenerator().build();
/// scene.add( terrain );
/// ```
///
/// ```swift
/// let terrain = TerrainGenerator().build()
/// scene.add(terrain)
/// ```
@MainActor
public final class TerrainGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: CGFloat = 1
        public var size: CGFloat = 200
        public var segments: Int = 192
        public var heightScale: CGFloat = 65
        public var frequency: CGFloat = 0.01
        public var octaves: Int = 5
        public var lacunarity: CGFloat = 1.97
        public var gain: CGFloat = 0.5
        public var erosion: CGFloat = 0.7
        public var warp: CGFloat = 0.35
        public var valleyBias: CGFloat = 1.2
        public var seaLevel: CGFloat = 0.15
        public var talus: CGFloat = 1
        public var talusPasses: Int = 12

        public init() {}
    }

    public static let defaults = Options()
    public var parameters = Options()
    public var minHeight: CGFloat = 0
    public var maxHeight: CGFloat = 1
    public var material: Material
    public var geometry: BufferGeometry?
    public var group: Group?
    public var heights: [CGFloat] = []
    public var gridSize: Int = 0
    public var minY: CGFloat = 0
    public var maxY: CGFloat = 0

    public init(parameters: Options = Options()) {
        self.parameters = parameters
        let standard = MeshStandardMaterial()
        standard.color = Color(0x6f7a55)
        standard.roughness = 0.9
        standard.metalness = 0
        self.material = standard
    }

    @discardableResult public func setSeed(_ value: CGFloat) -> TerrainGenerator {
        parameters.seed = value
        return self
    }
    @discardableResult public func setSize(_ value: CGFloat) -> TerrainGenerator {
        parameters.size = value
        return self
    }
    @discardableResult public func setSegments(_ value: Int) -> TerrainGenerator {
        parameters.segments = value
        return self
    }
    @discardableResult public func setHeightScale(_ value: CGFloat) -> TerrainGenerator {
        parameters.heightScale = value
        return self
    }
    @discardableResult public func setFrequency(_ value: CGFloat) -> TerrainGenerator {
        parameters.frequency = value
        return self
    }
    @discardableResult public func setOctaves(_ value: Int) -> TerrainGenerator {
        parameters.octaves = value
        return self
    }
    @discardableResult public func setLacunarity(_ value: CGFloat) -> TerrainGenerator {
        parameters.lacunarity = value
        return self
    }
    @discardableResult public func setGain(_ value: CGFloat) -> TerrainGenerator {
        parameters.gain = value
        return self
    }
    @discardableResult public func setErosion(_ value: CGFloat) -> TerrainGenerator {
        parameters.erosion = value
        return self
    }
    @discardableResult public func setWarp(_ value: CGFloat) -> TerrainGenerator {
        parameters.warp = value
        return self
    }
    @discardableResult public func setValleyBias(_ value: CGFloat) -> TerrainGenerator {
        parameters.valleyBias = value
        return self
    }
    @discardableResult public func setSeaLevel(_ value: CGFloat) -> TerrainGenerator {
        parameters.seaLevel = value
        return self
    }
    @discardableResult public func setTalus(_ value: CGFloat) -> TerrainGenerator {
        parameters.talus = value
        return self
    }
    @discardableResult public func setTalusPasses(_ value: Int) -> TerrainGenerator {
        parameters.talusPasses = value
        return self
    }

    /// Builds the terrain mesh group and bakes the height grid.
    public func build() -> Group {
        dispose()
        let p = parameters
        let n = p.segments + 1
        let half = p.size / 2
        var coord: [CGFloat] = []
        coord.reserveCapacity(n)
        for i in 0..<n {
            coord.append(CGFloat(i) / CGFloat(p.segments) * p.size - half)
        }
        let field = TerrainGenerator.heightField(p)
        var baked = [CGFloat](repeating: 0, count: n * n)
        for iz in 0..<n {
            for ix in 0..<n {
                baked[iz * n + ix] = field(coord[ix], coord[iz])
            }
        }
        if p.talusPasses > 0 {
            TerrainGenerator.thermalErode(&baked, n, p.size / CGFloat(p.segments), p.talus, p.talusPasses)
        }
        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        positions.reserveCapacity(n * n * 3)
        normals.reserveCapacity(n * n * 3)
        let cellSize = p.size / CGFloat(p.segments)
        var low = CGFloat.infinity
        var high = -CGFloat.infinity
        for iz in 0..<n {
            for ix in 0..<n {
                let o = iz * n + ix
                let y = baked[o]
                positions.append(coord[ix])
                positions.append(y)
                positions.append(coord[iz])
                let left = max(0, ix - 1)
                let right = min(n - 1, ix + 1)
                let back = max(0, iz - 1)
                let front = min(n - 1, iz + 1)
                let nx = (baked[iz * n + left] - baked[iz * n + right]) / CGFloat(right - left) * cellSize
                let nz = (baked[back * n + ix] - baked[front * n + ix]) / CGFloat(front - back) * cellSize
                let length = sqrt(nx * nx + 1 + nz * nz)
                normals.append(nx / length)
                normals.append(1 / length)
                normals.append(nz / length)
                if y < low { low = y }
                if y > high { high = y }
            }
        }
        var indices: [Int] = []
        indices.reserveCapacity(p.segments * p.segments * 6)
        for iz in 0..<p.segments {
            for ix in 0..<p.segments {
                let a = iz * n + ix
                let b = a + 1
                let c = a + n
                let d = c + 1
                let even = (ix + iz) % 2 == 0
                indices.append(a)
                indices.append(c)
                indices.append(even ? b : d)
                indices.append(even ? b : a)
                indices.append(even ? c : d)
                indices.append(even ? d : b)
            }
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        geometry.setIndex(indices)
        geometry.computeBoundingSphere()
        heights = baked
        gridSize = n
        minY = low
        maxY = high
        minHeight = low
        maxHeight = high
        if let standard = material as? MeshStandardMaterial {
            standard.color = Color(0x6f7a55)
            standard.roughness = 0.9
            standard.metalness = 0
        }
        let mesh = Mesh(geometry, material)
        mesh.castShadow = true
        mesh.receiveShadow = true
        let group = Group()
        group.name = "Terrain"
        group.add(mesh)
        self.geometry = geometry
        self.group = group
        return group
    }

    /// Returns the bilinearly interpolated world-space height at a point.
    public func sampleHeight(_ x: CGFloat, _ z: CGFloat) -> CGFloat {
        let p = parameters
        let n = gridSize
        guard n >= 2 else { return 0 }
        let half = p.size / 2
        let fx = max(0, min(CGFloat(p.segments), (x + half) / p.size * CGFloat(p.segments)))
        let fz = max(0, min(CGFloat(p.segments), (z + half) / p.size * CGFloat(p.segments)))
        let ix = min(n - 2, Int(floor(fx)))
        let iz = min(n - 2, Int(floor(fz)))
        let tx = fx - CGFloat(ix)
        let tz = fz - CGFloat(iz)
        let h00 = heights[iz * n + ix]
        let h10 = heights[iz * n + ix + 1]
        let h01 = heights[(iz + 1) * n + ix]
        let h11 = heights[(iz + 1) * n + ix + 1]
        return (h00 * (1 - tx) + h10 * tx) * (1 - tz) + (h01 * (1 - tx) + h11 * tx) * tz
    }

    /// Returns the surface flatness at a point; 1 is flat and approaches 0 on cliffs.
    public func sampleSlope(_ x: CGFloat, _ z: CGFloat) -> CGFloat {
        let e = parameters.size / CGFloat(parameters.segments)
        let hx = sampleHeight(x + e, z) - sampleHeight(x - e, z)
        let hz = sampleHeight(x, z + e) - sampleHeight(x, z - e)
        return 2 * e / sqrt(hx * hx + 4 * e * e + hz * hz)
    }

    /// Releases the baked geometry.
    public func dispose() {
        geometry?.dispose()
        geometry = nil
        group = nil
    }

    private static func heightField(_ p: Options) -> (CGFloat, CGFloat) -> CGFloat {
        let perlin = ImprovedNoise()
        let random = makeRandom(p.seed)
        let offsetX = random() * 256
        let offsetZ = random() * 256
        let slice = random() * 256

        func warpField(_ x: CGFloat, _ z: CGFloat, _ zr: CGFloat) -> CGFloat {
            var freq: CGFloat = 1
            var amp: CGFloat = 1
            var sum: CGFloat = 0
            var norm: CGFloat = 0
            for i in 0..<2 {
                sum += amp * perlin.noise(x * freq + offsetX, z * freq + offsetZ, zr + CGFloat(i) * 1.7)
                norm += amp
                freq *= p.lacunarity
                amp *= p.gain
            }
            return sum / norm
        }

        func eroded(_ x: CGFloat, _ z: CGFloat) -> CGFloat {
            var sum: CGFloat = 0
            var amp: CGFloat = 1
            var dX: CGFloat = 0
            var dZ: CGFloat = 0
            var px = x
            var pz = z
            var freq: CGFloat = 1
            let e: CGFloat = 0.004
            for i in 0..<p.octaves {
                let zr = slice + CGFloat(i) * 1.7
                let bx = px * freq + offsetX
                let bz = pz * freq + offsetZ
                let value = perlin.noise(bx, bz, zr)
                let nx = perlin.noise(bx + e, bz, zr)
                let nz = perlin.noise(bx, bz + e, zr)
                dX += (nx - value) / e * freq
                dZ += (nz - value) / e * freq
                sum += amp * value / (1 + p.erosion * (dX * dX + dZ * dZ))
                let rx = 0.8 * px - 0.6 * pz
                pz = 0.6 * px + 0.8 * pz
                px = rx
                freq *= p.lacunarity
                amp *= p.gain
            }
            return sum * 0.5 + 0.5
        }

        return { worldX, worldZ in
            let x = worldX * p.frequency
            let z = worldZ * p.frequency
            let wx = x + p.warp * warpField(x + 1.3, z + 7.2, slice + 40)
            let wz = z + p.warp * warpField(x + 5.2, z + 1.3, slice + 70)
            let h = pow(min(eroded(wx, wz) * 1.1, 1), p.valleyBias)
            return (h - p.seaLevel) * p.heightScale
        }
    }

    private static func thermalErode(
        _ h: inout [CGFloat],
        _ n: Int,
        _ cellSize: CGFloat,
        _ talus: CGFloat,
        _ passes: Int,
    ) {
        let drop = talus * cellSize
        let carry: CGFloat = 0.5
        var delta = [CGFloat](repeating: 0, count: n * n)
        let off = [-1, 1, -n, n]
        for _ in 0..<passes {
            for i in delta.indices { delta[i] = 0 }
            for z in 0..<n {
                for x in 0..<n {
                    let i = z * n + x
                    let hi = h[i]
                    var overflow = [CGFloat](repeating: 0, count: 4)
                    overflow[0] = x > 0 ? hi - h[i - 1] - drop : 0
                    overflow[1] = x < n - 1 ? hi - h[i + 1] - drop : 0
                    overflow[2] = z > 0 ? hi - h[i - n] - drop : 0
                    overflow[3] = z < n - 1 ? hi - h[i + n] - drop : 0
                    var sum: CGFloat = 0
                    var peak: CGFloat = 0
                    for k in 0..<4 {
                        let d = overflow[k]
                        if d <= 0 {
                            overflow[k] = 0
                            continue
                        }
                        sum += d
                        if d > peak { peak = d }
                    }
                    if sum <= 0 { continue }
                    let move = carry * peak
                    delta[i] -= move
                    for k in 0..<4 where overflow[k] > 0 {
                        delta[i + off[k]] += move * overflow[k] / sum
                    }
                }
            }
            for k in 0..<(n * n) { h[k] += delta[k] }
        }
    }

    private static func makeRandom(_ seed: CGFloat) -> () -> CGFloat {
        var s = UInt32(bitPattern: Int32(seed)) == 0 ? UInt32(1) : UInt32(bitPattern: Int32(seed))
        return {
            s = s &+ 0x6D2B_79F5
            var t = (s ^ (s >> 15)) &* (s | 1)
            t = (t &+ ((t ^ (t >> 7)) &* (t | 61))) ^ t
            return CGFloat((t ^ (t >> 14)) >> 0) / 4_294_967_296
        }
    }
}
