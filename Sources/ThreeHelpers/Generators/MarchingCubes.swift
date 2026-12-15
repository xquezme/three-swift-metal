import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A marching-cubes metaball surface mesh.
///
/// ```js
/// const cubes = new MarchingCubes( 28, material );
/// cubes.addBall( 0.5, 0.5, 0.5, 0.5, 12 );
/// ```
///
/// ```swift
/// let cubes = MarchingCubes(resolution: 28, material: material)
/// cubes.addBall(ballx: 0.5, bally: 0.5, ballz: 0.5, strength: 0.5, subtract: 12)
/// ```
@MainActor
public final class MarchingCubes: Mesh {
    /// Whether this object is a marching cubes mesh.
    public let isMarchingCubes: Bool = true
    /// Whether UV coordinates are generated.
    public var enableUvs: Bool
    /// Whether vertex colors are generated.
    public var enableColors: Bool
    /// The surface isolation threshold.
    public var isolation: CGFloat = 80
    public var resolution: Int = 0
    public var size: Int = 0
    public var size2: Int = 0
    public var size3: Int = 0
    public var halfsize: CGFloat = 0
    public var delta: CGFloat = 0
    public var yd: Int = 0
    public var zd: Int = 0
    public var field: [CGFloat] = []
    public var normalCache: [CGFloat] = []
    public var palette: [CGFloat] = []
    public var positionArray: [CGFloat] = []
    public var normalArray: [CGFloat] = []
    public var uvArray: [CGFloat] = []
    public var colorArray: [CGFloat] = []
    public var maxPolyCount: Int = 10000

    private var vlist = [CGFloat](repeating: 0, count: 36)
    private var nlist = [CGFloat](repeating: 0, count: 36)
    private var clist = [CGFloat](repeating: 0, count: 36)

    public required init() {
        enableUvs = false
        enableColors = false
        super.init()
        type = "MarchingCubes"
    }

    /// Creates a marching cubes mesh with a resolution and material.
    public init(
        resolution: Int,
        material: Material = MeshStandardMaterial(),
        enableUvs: Bool = false,
        enableColors: Bool = false,
        maxPolyCount: Int = 10000,
    ) {
        self.enableUvs = enableUvs
        self.enableColors = enableColors
        self.maxPolyCount = maxPolyCount
        super.init()
        self.material = material
        type = "MarchingCubes"
        initField(resolution)
    }

    /// Resets the field and geometry buffers for a resolution.
    public func initField(_ resolution: Int) {
        self.resolution = resolution
        size = resolution
        size2 = size * size
        size3 = size2 * size
        halfsize = CGFloat(size) / 2
        delta = 2 / CGFloat(size)
        yd = size
        zd = size2
        field = [CGFloat](repeating: 0, count: size3)
        normalCache = [CGFloat](repeating: 0, count: size3 * 3)
        palette = [CGFloat](repeating: 0, count: size3 * 3)
        count = 0
        let maxVertexCount = maxPolyCount * 3
        positionArray = [CGFloat](repeating: 0, count: maxVertexCount * 3)
        normalArray = [CGFloat](repeating: 0, count: maxVertexCount * 3)
        if enableUvs { uvArray = [CGFloat](repeating: 0, count: maxVertexCount * 2) }
        if enableColors { colorArray = [CGFloat](repeating: 0, count: maxVertexCount * 3) }
        geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positionArray, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normalArray, 3))
        if enableUvs { geometry.setAttribute("uv", Float32BufferAttribute(uvArray, 2)) }
        if enableColors { geometry.setAttribute("color", Float32BufferAttribute(colorArray, 3)) }
        geometry.boundingSphere = Sphere(Vector3(), 1)
    }

    /// Adds a metaball source to the scalar field.
    public func addBall(
        ballx: CGFloat,
        bally: CGFloat,
        ballz: CGFloat,
        strength: CGFloat,
        subtract: CGFloat = 12,
        colors: Color? = nil,
    ) {
        let sign: CGFloat = strength < 0 ? -1 : 1
        let strengthAbs = abs(strength)
        let ballColor = colors ?? Color(0xffffff)
        let radius = CGFloat(size) * sqrt(strengthAbs / subtract)
        let zs = ballz * CGFloat(size)
        let ys = bally * CGFloat(size)
        let xs = ballx * CGFloat(size)
        let minZ = max(1, Int(floor(zs - radius)))
        let maxZ = min(size - 1, Int(floor(zs + radius)))
        let minY = max(1, Int(floor(ys - radius)))
        let maxY = min(size - 1, Int(floor(ys + radius)))
        let minX = max(1, Int(floor(xs - radius)))
        let maxX = min(size - 1, Int(floor(xs + radius)))
        guard minX < maxX, minY < maxY, minZ < maxZ else { return }
        let sizeF = CGFloat(size)
        for z in minZ..<maxZ {
            let zOffset = size2 * z
            let fz = CGFloat(z) / sizeF - ballz
            let fz2 = fz * fz
            for y in minY..<maxY {
                let yOffset = zOffset + size * y
                let fy = CGFloat(y) / sizeF - bally
                let fy2 = fy * fy
                for x in minX..<maxX {
                    let fx = CGFloat(x) / sizeF - ballx
                    let val = strengthAbs / (0.000001 + fx * fx + fy2 + fz2) - subtract
                    if val > 0 {
                        field[yOffset + x] += val * sign
                        let dx = CGFloat(x) - xs
                        let dy = CGFloat(y) - ys
                        let dz = CGFloat(z) - zs
                        let ratio = sqrt(dx * dx + dy * dy + dz * dz) / radius
                        let contrib = 1 - ratio * ratio * ratio * (ratio * (ratio * 6 - 15) + 10)
                        let index = (yOffset + x) * 3
                        palette[index] += ballColor.r * contrib
                        palette[index + 1] += ballColor.g * contrib
                        palette[index + 2] += ballColor.b * contrib
                    }
                }
            }
        }
    }

    /// Adds a metaball source at unit coordinates.
    public func addBall(
        _ ballx: CGFloat,
        _ bally: CGFloat,
        _ ballz: CGFloat,
        _ strength: CGFloat,
        _ subtract: CGFloat = 12,
        colors: Color? = nil,
    ) {
        addBall(ballx: ballx, bally: bally, ballz: ballz, strength: strength, subtract: subtract, colors: colors)
    }

    /// Adds a planar field source along X.
    public func addPlaneX(strength: CGFloat, subtract: CGFloat) {
        let distance = min(CGFloat(size), CGFloat(size) * sqrt(strength / subtract))
        var x = 0
        while CGFloat(x) < distance {
            let xdiv = CGFloat(x) / CGFloat(size)
            let val = strength / (0.0001 + xdiv * xdiv) - subtract
            if val > 0 {
                for y in 0..<size {
                    let cxy = x + y * yd
                    for z in 0..<size { field[zd * z + cxy] += val }
                }
            }
            x += 1
        }
    }

    /// Adds a planar field source along Y.
    public func addPlaneY(strength: CGFloat, subtract: CGFloat) {
        let distance = min(CGFloat(size), CGFloat(size) * sqrt(strength / subtract))
        var y = 0
        while CGFloat(y) < distance {
            let ydiv = CGFloat(y) / CGFloat(size)
            let val = strength / (0.0001 + ydiv * ydiv) - subtract
            if val > 0 {
                for x in 0..<size {
                    let cxy = y * yd + x
                    for z in 0..<size { field[zd * z + cxy] += val }
                }
            }
            y += 1
        }
    }

    /// Adds a planar field source along Z.
    public func addPlaneZ(strength: CGFloat, subtract: CGFloat) {
        let distance = min(CGFloat(size), CGFloat(size) * sqrt(strength / subtract))
        var z = 0
        while CGFloat(z) < distance {
            let zdiv = CGFloat(z) / CGFloat(size)
            let val = strength / (0.0001 + zdiv * zdiv) - subtract
            if val > 0 {
                let zOffset = zd * z
                for y in 0..<size {
                    for x in 0..<size { field[zOffset + y * yd + x] += val }
                }
            }
            z += 1
        }
    }

    /// Clears the scalar field, normals, and palette.
    public func reset() {
        for i in 0..<size3 {
            field[i] = 0
            let index = i * 3
            normalCache[index] = 0
            palette[index] = 0
            palette[index + 1] = 0
            palette[index + 2] = 0
        }
    }

    /// Rebuilds the surface geometry from the current field.
    public func update() {
        count = 0
        let smin2 = size - 2
        guard smin2 > 1 else { return }
        for z in 1..<smin2 {
            let zOffset = size2 * z
            let fz = (CGFloat(z) - halfsize) / halfsize
            for y in 1..<smin2 {
                let yOffset = zOffset + size * y
                let fy = (CGFloat(y) - halfsize) / halfsize
                for x in 1..<smin2 {
                    let fx = (CGFloat(x) - halfsize) / halfsize
                    let q = yOffset + x
                    _ = polygonize(fx, fy, fz, q, isolation)
                }
            }
        }
        let vertexCount = count
        geometry.setAttribute(
            "position",
            Float32BufferAttribute(Array(positionArray.prefix(max(vertexCount, 3) * 3)), 3),
        )
        geometry.setAttribute(
            "normal",
            Float32BufferAttribute(Array(normalArray.prefix(max(vertexCount, 3) * 3)), 3),
        )
        if enableUvs {
            geometry.setAttribute("uv", Float32BufferAttribute(Array(uvArray.prefix(max(vertexCount, 3) * 2)), 2))
        }
        if enableColors {
            geometry.setAttribute(
                "color",
                Float32BufferAttribute(Array(colorArray.prefix(max(vertexCount, 3) * 3)), 3),
            )
        }
        geometry.setDrawRange(0, CGFloat(vertexCount))
    }

    private func lerp(_ a: CGFloat, _ b: CGFloat, _ t: CGFloat) -> CGFloat { a + (b - a) * t }

    private func compNorm(_ q: Int) {
        let q3 = q * 3
        if normalCache[q3] == 0 {
            normalCache[q3] = field[q - 1] - field[q + 1]
            normalCache[q3 + 1] = field[q - yd] - field[q + yd]
            normalCache[q3 + 2] = field[q - zd] - field[q + zd]
        }
    }

    private func vIntX(
        _ q: Int,
        _ offset: Int,
        _ isol: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
        _ z: CGFloat,
        _ valp1: CGFloat,
        _ valp2: CGFloat,
        _ c1: Int,
        _ c2: Int,
    ) {
        let mu = (isol - valp1) / (valp2 - valp1)
        vlist[offset] = x + mu * delta
        vlist[offset + 1] = y
        vlist[offset + 2] = z
        nlist[offset] = lerp(normalCache[q], normalCache[q + 3], mu)
        nlist[offset + 1] = lerp(normalCache[q + 1], normalCache[q + 4], mu)
        nlist[offset + 2] = lerp(normalCache[q + 2], normalCache[q + 5], mu)
        clist[offset] = lerp(palette[c1 * 3], palette[c2 * 3], mu)
        clist[offset + 1] = lerp(palette[c1 * 3 + 1], palette[c2 * 3 + 1], mu)
        clist[offset + 2] = lerp(palette[c1 * 3 + 2], palette[c2 * 3 + 2], mu)
    }

    private func vIntY(
        _ q: Int,
        _ offset: Int,
        _ isol: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
        _ z: CGFloat,
        _ valp1: CGFloat,
        _ valp2: CGFloat,
        _ c1: Int,
        _ c2: Int,
    ) {
        let mu = (isol - valp1) / (valp2 - valp1)
        vlist[offset] = x
        vlist[offset + 1] = y + mu * delta
        vlist[offset + 2] = z
        let q2 = q + yd * 3
        nlist[offset] = lerp(normalCache[q], normalCache[q2], mu)
        nlist[offset + 1] = lerp(normalCache[q + 1], normalCache[q2 + 1], mu)
        nlist[offset + 2] = lerp(normalCache[q + 2], normalCache[q2 + 2], mu)
        clist[offset] = lerp(palette[c1 * 3], palette[c2 * 3], mu)
        clist[offset + 1] = lerp(palette[c1 * 3 + 1], palette[c2 * 3 + 1], mu)
        clist[offset + 2] = lerp(palette[c1 * 3 + 2], palette[c2 * 3 + 2], mu)
    }

    private func vIntZ(
        _ q: Int,
        _ offset: Int,
        _ isol: CGFloat,
        _ x: CGFloat,
        _ y: CGFloat,
        _ z: CGFloat,
        _ valp1: CGFloat,
        _ valp2: CGFloat,
        _ c1: Int,
        _ c2: Int,
    ) {
        let mu = (isol - valp1) / (valp2 - valp1)
        vlist[offset] = x
        vlist[offset + 1] = y
        vlist[offset + 2] = z + mu * delta
        let q2 = q + zd * 3
        nlist[offset] = lerp(normalCache[q], normalCache[q2], mu)
        nlist[offset + 1] = lerp(normalCache[q + 1], normalCache[q2 + 1], mu)
        nlist[offset + 2] = lerp(normalCache[q + 2], normalCache[q2 + 2], mu)
        clist[offset] = lerp(palette[c1 * 3], palette[c2 * 3], mu)
        clist[offset + 1] = lerp(palette[c1 * 3 + 1], palette[c2 * 3 + 1], mu)
        clist[offset + 2] = lerp(palette[c1 * 3 + 2], palette[c2 * 3 + 2], mu)
    }

    private func polygonize(_ fx: CGFloat, _ fy: CGFloat, _ fz: CGFloat, _ q: Int, _ isol: CGFloat) -> Int {
        let q1 = q + 1
        let qy = q + yd
        let qz = q + zd
        let q1y = q1 + yd
        let q1z = q1 + zd
        let qyz = q + yd + zd
        let q1yz = q1 + yd + zd
        var cubeindex = 0
        let field0 = field[q]
        let field1 = field[q1]
        let field2 = field[qy]
        let field3 = field[q1y]
        let field4 = field[qz]
        let field5 = field[q1z]
        let field6 = field[qyz]
        let field7 = field[q1yz]
        if field0 < isol { cubeindex |= 1 }
        if field1 < isol { cubeindex |= 2 }
        if field2 < isol { cubeindex |= 8 }
        if field3 < isol { cubeindex |= 4 }
        if field4 < isol { cubeindex |= 16 }
        if field5 < isol { cubeindex |= 32 }
        if field6 < isol { cubeindex |= 128 }
        if field7 < isol { cubeindex |= 64 }
        let bits = Self.edgeTable[cubeindex]
        if bits == 0 { return 0 }
        let d = delta
        let fx2 = fx + d
        let fy2 = fy + d
        let fz2 = fz + d
        if bits & 1 != 0 {
            compNorm(q)
            compNorm(q1)
            vIntX(q * 3, 0, isol, fx, fy, fz, field0, field1, q, q1)
        }
        if bits & 2 != 0 {
            compNorm(q1)
            compNorm(q1y)
            vIntY(q1 * 3, 3, isol, fx2, fy, fz, field1, field3, q1, q1y)
        }
        if bits & 4 != 0 {
            compNorm(qy)
            compNorm(q1y)
            vIntX(qy * 3, 6, isol, fx, fy2, fz, field2, field3, qy, q1y)
        }
        if bits & 8 != 0 {
            compNorm(q)
            compNorm(qy)
            vIntY(q * 3, 9, isol, fx, fy, fz, field0, field2, q, qy)
        }
        if bits & 16 != 0 {
            compNorm(qz)
            compNorm(q1z)
            vIntX(qz * 3, 12, isol, fx, fy, fz2, field4, field5, qz, q1z)
        }
        if bits & 32 != 0 {
            compNorm(q1z)
            compNorm(q1yz)
            vIntY(q1z * 3, 15, isol, fx2, fy, fz2, field5, field7, q1z, q1yz)
        }
        if bits & 64 != 0 {
            compNorm(qyz)
            compNorm(q1yz)
            vIntX(qyz * 3, 18, isol, fx, fy2, fz2, field6, field7, qyz, q1yz)
        }
        if bits & 128 != 0 {
            compNorm(qz)
            compNorm(qyz)
            vIntY(qz * 3, 21, isol, fx, fy, fz2, field4, field6, qz, qyz)
        }
        if bits & 256 != 0 {
            compNorm(q)
            compNorm(qz)
            vIntZ(q * 3, 24, isol, fx, fy, fz, field0, field4, q, qz)
        }
        if bits & 512 != 0 {
            compNorm(q1)
            compNorm(q1z)
            vIntZ(q1 * 3, 27, isol, fx2, fy, fz, field1, field5, q1, q1z)
        }
        if bits & 1024 != 0 {
            compNorm(q1y)
            compNorm(q1yz)
            vIntZ(q1y * 3, 30, isol, fx2, fy2, fz, field3, field7, q1y, q1yz)
        }
        if bits & 2048 != 0 {
            compNorm(qy)
            compNorm(qyz)
            vIntZ(qy * 3, 33, isol, fx, fy2, fz, field2, field6, qy, qyz)
        }
        cubeindex <<= 4
        var i = 0
        var numtris = 0
        while Int(Self.triTable[cubeindex + i]) != -1 {
            let o1 = cubeindex + i
            let o2 = o1 + 1
            let o3 = o1 + 2
            posNormTriV(3 * Int(Self.triTable[o1]), 3 * Int(Self.triTable[o2]), 3 * Int(Self.triTable[o3]))
            i += 3
            numtris += 1
        }
        return numtris
    }

    private func posNormTriV(_ o1: Int, _ o2: Int, _ o3: Int) {
        guard count + 3 <= maxPolyCount * 3 else { return }
        let c = count * 3
        if c + 8 >= positionArray.count { return }
        positionArray[c] = vlist[o1]
        positionArray[c + 1] = vlist[o1 + 1]
        positionArray[c + 2] = vlist[o1 + 2]
        positionArray[c + 3] = vlist[o2]
        positionArray[c + 4] = vlist[o2 + 1]
        positionArray[c + 5] = vlist[o2 + 2]
        positionArray[c + 6] = vlist[o3]
        positionArray[c + 7] = vlist[o3 + 1]
        positionArray[c + 8] = vlist[o3 + 2]
        normalArray[c] = nlist[o1]
        normalArray[c + 1] = nlist[o1 + 1]
        normalArray[c + 2] = nlist[o1 + 2]
        normalArray[c + 3] = nlist[o2]
        normalArray[c + 4] = nlist[o2 + 1]
        normalArray[c + 5] = nlist[o2 + 2]
        normalArray[c + 6] = nlist[o3]
        normalArray[c + 7] = nlist[o3 + 1]
        normalArray[c + 8] = nlist[o3 + 2]
        if enableUvs {
            let d = count * 2
            if d + 5 < uvArray.count {
                uvArray[d] = vlist[o1]
                uvArray[d + 1] = vlist[o1 + 2]
                uvArray[d + 2] = vlist[o2]
                uvArray[d + 3] = vlist[o2 + 2]
                uvArray[d + 4] = vlist[o3]
                uvArray[d + 5] = vlist[o3 + 2]
            }
        }
        if enableColors {
            colorArray[c] = clist[o1]
            colorArray[c + 1] = clist[o1 + 1]
            colorArray[c + 2] = clist[o1 + 2]
            colorArray[c + 3] = clist[o2]
            colorArray[c + 4] = clist[o2 + 1]
            colorArray[c + 5] = clist[o2 + 2]
            colorArray[c + 6] = clist[o3]
            colorArray[c + 7] = clist[o3 + 1]
            colorArray[c + 8] = clist[o3 + 2]
        }
        count += 3
    }

    private static let edgeTable: [Int32] = [
        0, 265, 515, 778, 1030, 1295, 1541, 1804, 2060, 2309, 2575, 2822, 3082, 3331, 3593, 3840, 400, 153, 915, 666,
        1430, 1183, 1941, 1692, 2460, 2197, 2975, 2710, 3482, 3219, 3993, 3728, 560, 825, 51, 314, 1590, 1855, 1077,
        1340, 2620, 2869, 2111, 2358, 3642, 3891, 3129, 3376, 928, 681, 419, 170, 1958, 1711, 1445, 1196, 2988, 2725,
        2479, 2214, 4010, 3747, 3497, 3232, 1120, 1385, 1635, 1898, 102, 367, 613, 876, 3180, 3429, 3695, 3942, 2154,
        2403, 2665, 2912, 1520, 1273, 2035, 1786, 502, 255, 1013, 764, 3580, 3317, 4095, 3830, 2554, 2291, 3065, 2800,
        1616, 1881, 1107, 1370, 598, 863, 85, 348, 3676, 3925, 3167, 3414, 2650, 2899, 2137, 2384, 1984, 1737, 1475,
        1226, 966, 719, 453, 204, 4044, 3781, 3535, 3270, 3018, 2755, 2505, 2240, 2240, 2505, 2755, 3018, 3270, 3535,
        3781, 4044, 204, 453, 719, 966, 1226, 1475, 1737, 1984, 2384, 2137, 2899, 2650, 3414, 3167, 3925, 3676, 348, 85,
        863, 598, 1370, 1107, 1881, 1616, 2800, 3065, 2291, 2554, 3830, 4095, 3317, 3580, 764, 1013, 255, 502, 1786,
        2035, 1273, 1520, 2912, 2665, 2403, 2154, 3942, 3695, 3429, 3180, 876, 613, 367, 102, 1898, 1635, 1385, 1120,
        3232, 3497, 3747, 4010, 2214, 2479, 2725, 2988, 1196, 1445, 1711, 1958, 170, 419, 681, 928, 3376, 3129, 3891,
        3642, 2358, 2111, 2869, 2620, 1340, 1077, 1855, 1590, 314, 51, 825, 560, 3728, 3993, 3219, 3482, 2710, 2975,
        2197, 2460, 1692, 1941, 1183, 1430, 666, 915, 153, 400, 3840, 3593, 3331, 3082, 2822, 2575, 2309, 2060, 1804,
        1541, 1295, 1030, 778, 515, 265, 0,
    ]
    private static let triTable: [Int32] = [
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 8, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, -1, 0, 1, 9, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 8, 3, 9, 8, 1, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, 1, 2, 10, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 8, 3, 1, 2, 10, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, 9, 2, 10, 0, 2, 9, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 8, 3, 2, 10, 8, 10, 9,
        8, -1, -1, -1, -1, -1, -1, -1, 3, 11, 2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 11, 2, 8, 11, 0,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 9, 0, 2, 3, 11, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 11, 2, 1,
        9, 11, 9, 8, 11, -1, -1, -1, -1, -1, -1, -1, 3, 10, 1, 11, 10, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 10,
        1, 0, 8, 10, 8, 11, 10, -1, -1, -1, -1, -1, -1, -1, 3, 9, 0, 3, 11, 9, 11, 10, 9, -1, -1, -1, -1, -1, -1, -1, 9,
        8, 10, 10, 8, 11, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 7, 8, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, 4, 3, 0, 7, 3, 4, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 1, 9, 8, 4, 7, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, -1, 4, 1, 9, 4, 7, 1, 7, 3, 1, -1, -1, -1, -1, -1, -1, -1, 1, 2, 10, 8, 4, 7, -1, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, 3, 4, 7, 3, 0, 4, 1, 2, 10, -1, -1, -1, -1, -1, -1, -1, 9, 2, 10, 9, 0, 2, 8, 4, 7, -1, -1, -1,
        -1, -1, -1, -1, 2, 10, 9, 2, 9, 7, 2, 7, 3, 7, 9, 4, -1, -1, -1, -1, 8, 4, 7, 3, 11, 2, -1, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, 11, 4, 7, 11, 2, 4, 2, 0, 4, -1, -1, -1, -1, -1, -1, -1, 9, 0, 1, 8, 4, 7, 2, 3, 11, -1, -1, -1,
        -1, -1, -1, -1, 4, 7, 11, 9, 4, 11, 9, 11, 2, 9, 2, 1, -1, -1, -1, -1, 3, 10, 1, 3, 11, 10, 7, 8, 4, -1, -1, -1,
        -1, -1, -1, -1, 1, 11, 10, 1, 4, 11, 1, 0, 4, 7, 11, 4, -1, -1, -1, -1, 4, 7, 8, 9, 0, 11, 9, 11, 10, 11, 0, 3,
        -1, -1, -1, -1, 4, 7, 11, 4, 11, 9, 9, 11, 10, -1, -1, -1, -1, -1, -1, -1, 9, 5, 4, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, 9, 5, 4, 0, 8, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 5, 4, 1, 5, 0, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, 8, 5, 4, 8, 3, 5, 3, 1, 5, -1, -1, -1, -1, -1, -1, -1, 1, 2, 10, 9, 5, 4, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, 3, 0, 8, 1, 2, 10, 4, 9, 5, -1, -1, -1, -1, -1, -1, -1, 5, 2, 10, 5, 4, 2, 4, 0,
        2, -1, -1, -1, -1, -1, -1, -1, 2, 10, 5, 3, 2, 5, 3, 5, 4, 3, 4, 8, -1, -1, -1, -1, 9, 5, 4, 2, 3, 11, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, 0, 11, 2, 0, 8, 11, 4, 9, 5, -1, -1, -1, -1, -1, -1, -1, 0, 5, 4, 0, 1, 5, 2, 3,
        11, -1, -1, -1, -1, -1, -1, -1, 2, 1, 5, 2, 5, 8, 2, 8, 11, 4, 8, 5, -1, -1, -1, -1, 10, 3, 11, 10, 1, 3, 9, 5,
        4, -1, -1, -1, -1, -1, -1, -1, 4, 9, 5, 0, 8, 1, 8, 10, 1, 8, 11, 10, -1, -1, -1, -1, 5, 4, 0, 5, 0, 11, 5, 11,
        10, 11, 0, 3, -1, -1, -1, -1, 5, 4, 8, 5, 8, 10, 10, 8, 11, -1, -1, -1, -1, -1, -1, -1, 9, 7, 8, 5, 7, 9, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, 9, 3, 0, 9, 5, 3, 5, 7, 3, -1, -1, -1, -1, -1, -1, -1, 0, 7, 8, 0, 1, 7, 1,
        5, 7, -1, -1, -1, -1, -1, -1, -1, 1, 5, 3, 3, 5, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 9, 7, 8, 9, 5, 7,
        10, 1, 2, -1, -1, -1, -1, -1, -1, -1, 10, 1, 2, 9, 5, 0, 5, 3, 0, 5, 7, 3, -1, -1, -1, -1, 8, 0, 2, 8, 2, 5, 8,
        5, 7, 10, 5, 2, -1, -1, -1, -1, 2, 10, 5, 2, 5, 3, 3, 5, 7, -1, -1, -1, -1, -1, -1, -1, 7, 9, 5, 7, 8, 9, 3, 11,
        2, -1, -1, -1, -1, -1, -1, -1, 9, 5, 7, 9, 7, 2, 9, 2, 0, 2, 7, 11, -1, -1, -1, -1, 2, 3, 11, 0, 1, 8, 1, 7, 8,
        1, 5, 7, -1, -1, -1, -1, 11, 2, 1, 11, 1, 7, 7, 1, 5, -1, -1, -1, -1, -1, -1, -1, 9, 5, 8, 8, 5, 7, 10, 1, 3,
        10, 3, 11, -1, -1, -1, -1, 5, 7, 0, 5, 0, 9, 7, 11, 0, 1, 0, 10, 11, 10, 0, -1, 11, 10, 0, 11, 0, 3, 10, 5, 0,
        8, 0, 7, 5, 7, 0, -1, 11, 10, 5, 7, 11, 5, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 10, 6, 5, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, 0, 8, 3, 5, 10, 6, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 9, 0, 1, 5, 10, 6,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 8, 3, 1, 9, 8, 5, 10, 6, -1, -1, -1, -1, -1, -1, -1, 1, 6, 5, 2, 6,
        1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 6, 5, 1, 2, 6, 3, 0, 8, -1, -1, -1, -1, -1, -1, -1, 9, 6, 5, 9, 0,
        6, 0, 2, 6, -1, -1, -1, -1, -1, -1, -1, 5, 9, 8, 5, 8, 2, 5, 2, 6, 3, 2, 8, -1, -1, -1, -1, 2, 3, 11, 10, 6, 5,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 11, 0, 8, 11, 2, 0, 10, 6, 5, -1, -1, -1, -1, -1, -1, -1, 0, 1, 9, 2, 3,
        11, 5, 10, 6, -1, -1, -1, -1, -1, -1, -1, 5, 10, 6, 1, 9, 2, 9, 11, 2, 9, 8, 11, -1, -1, -1, -1, 6, 3, 11, 6, 5,
        3, 5, 1, 3, -1, -1, -1, -1, -1, -1, -1, 0, 8, 11, 0, 11, 5, 0, 5, 1, 5, 11, 6, -1, -1, -1, -1, 3, 11, 6, 0, 3,
        6, 0, 6, 5, 0, 5, 9, -1, -1, -1, -1, 6, 5, 9, 6, 9, 11, 11, 9, 8, -1, -1, -1, -1, -1, -1, -1, 5, 10, 6, 4, 7, 8,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 3, 0, 4, 7, 3, 6, 5, 10, -1, -1, -1, -1, -1, -1, -1, 1, 9, 0, 5, 10,
        6, 8, 4, 7, -1, -1, -1, -1, -1, -1, -1, 10, 6, 5, 1, 9, 7, 1, 7, 3, 7, 9, 4, -1, -1, -1, -1, 6, 1, 2, 6, 5, 1,
        4, 7, 8, -1, -1, -1, -1, -1, -1, -1, 1, 2, 5, 5, 2, 6, 3, 0, 4, 3, 4, 7, -1, -1, -1, -1, 8, 4, 7, 9, 0, 5, 0, 6,
        5, 0, 2, 6, -1, -1, -1, -1, 7, 3, 9, 7, 9, 4, 3, 2, 9, 5, 9, 6, 2, 6, 9, -1, 3, 11, 2, 7, 8, 4, 10, 6, 5, -1,
        -1, -1, -1, -1, -1, -1, 5, 10, 6, 4, 7, 2, 4, 2, 0, 2, 7, 11, -1, -1, -1, -1, 0, 1, 9, 4, 7, 8, 2, 3, 11, 5, 10,
        6, -1, -1, -1, -1, 9, 2, 1, 9, 11, 2, 9, 4, 11, 7, 11, 4, 5, 10, 6, -1, 8, 4, 7, 3, 11, 5, 3, 5, 1, 5, 11, 6,
        -1, -1, -1, -1, 5, 1, 11, 5, 11, 6, 1, 0, 11, 7, 11, 4, 0, 4, 11, -1, 0, 5, 9, 0, 6, 5, 0, 3, 6, 11, 6, 3, 8, 4,
        7, -1, 6, 5, 9, 6, 9, 11, 4, 7, 9, 7, 11, 9, -1, -1, -1, -1, 10, 4, 9, 6, 4, 10, -1, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, 4, 10, 6, 4, 9, 10, 0, 8, 3, -1, -1, -1, -1, -1, -1, -1, 10, 0, 1, 10, 6, 0, 6, 4, 0, -1, -1, -1, -1,
        -1, -1, -1, 8, 3, 1, 8, 1, 6, 8, 6, 4, 6, 1, 10, -1, -1, -1, -1, 1, 4, 9, 1, 2, 4, 2, 6, 4, -1, -1, -1, -1, -1,
        -1, -1, 3, 0, 8, 1, 2, 9, 2, 4, 9, 2, 6, 4, -1, -1, -1, -1, 0, 2, 4, 4, 2, 6, -1, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, 8, 3, 2, 8, 2, 4, 4, 2, 6, -1, -1, -1, -1, -1, -1, -1, 10, 4, 9, 10, 6, 4, 11, 2, 3, -1, -1, -1, -1, -1,
        -1, -1, 0, 8, 2, 2, 8, 11, 4, 9, 10, 4, 10, 6, -1, -1, -1, -1, 3, 11, 2, 0, 1, 6, 0, 6, 4, 6, 1, 10, -1, -1, -1,
        -1, 6, 4, 1, 6, 1, 10, 4, 8, 1, 2, 1, 11, 8, 11, 1, -1, 9, 6, 4, 9, 3, 6, 9, 1, 3, 11, 6, 3, -1, -1, -1, -1, 8,
        11, 1, 8, 1, 0, 11, 6, 1, 9, 1, 4, 6, 4, 1, -1, 3, 11, 6, 3, 6, 0, 0, 6, 4, -1, -1, -1, -1, -1, -1, -1, 6, 4, 8,
        11, 6, 8, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 7, 10, 6, 7, 8, 10, 8, 9, 10, -1, -1, -1, -1, -1, -1, -1, 0,
        7, 3, 0, 10, 7, 0, 9, 10, 6, 7, 10, -1, -1, -1, -1, 10, 6, 7, 1, 10, 7, 1, 7, 8, 1, 8, 0, -1, -1, -1, -1, 10, 6,
        7, 10, 7, 1, 1, 7, 3, -1, -1, -1, -1, -1, -1, -1, 1, 2, 6, 1, 6, 8, 1, 8, 9, 8, 6, 7, -1, -1, -1, -1, 2, 6, 9,
        2, 9, 1, 6, 7, 9, 0, 9, 3, 7, 3, 9, -1, 7, 8, 0, 7, 0, 6, 6, 0, 2, -1, -1, -1, -1, -1, -1, -1, 7, 3, 2, 6, 7, 2,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 3, 11, 10, 6, 8, 10, 8, 9, 8, 6, 7, -1, -1, -1, -1, 2, 0, 7, 2, 7,
        11, 0, 9, 7, 6, 7, 10, 9, 10, 7, -1, 1, 8, 0, 1, 7, 8, 1, 10, 7, 6, 7, 10, 2, 3, 11, -1, 11, 2, 1, 11, 1, 7, 10,
        6, 1, 6, 7, 1, -1, -1, -1, -1, 8, 9, 6, 8, 6, 7, 9, 1, 6, 11, 6, 3, 1, 3, 6, -1, 0, 9, 1, 11, 6, 7, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, 7, 8, 0, 7, 0, 6, 3, 11, 0, 11, 6, 0, -1, -1, -1, -1, 7, 11, 6, -1, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, 7, 6, 11, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 3, 0, 8, 11, 7, 6,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 1, 9, 11, 7, 6, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 8, 1, 9, 8,
        3, 1, 11, 7, 6, -1, -1, -1, -1, -1, -1, -1, 10, 1, 2, 6, 11, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 2,
        10, 3, 0, 8, 6, 11, 7, -1, -1, -1, -1, -1, -1, -1, 2, 9, 0, 2, 10, 9, 6, 11, 7, -1, -1, -1, -1, -1, -1, -1, 6,
        11, 7, 2, 10, 3, 10, 8, 3, 10, 9, 8, -1, -1, -1, -1, 7, 2, 3, 6, 2, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        7, 0, 8, 7, 6, 0, 6, 2, 0, -1, -1, -1, -1, -1, -1, -1, 2, 7, 6, 2, 3, 7, 0, 1, 9, -1, -1, -1, -1, -1, -1, -1, 1,
        6, 2, 1, 8, 6, 1, 9, 8, 8, 7, 6, -1, -1, -1, -1, 10, 7, 6, 10, 1, 7, 1, 3, 7, -1, -1, -1, -1, -1, -1, -1, 10, 7,
        6, 1, 7, 10, 1, 8, 7, 1, 0, 8, -1, -1, -1, -1, 0, 3, 7, 0, 7, 10, 0, 10, 9, 6, 10, 7, -1, -1, -1, -1, 7, 6, 10,
        7, 10, 8, 8, 10, 9, -1, -1, -1, -1, -1, -1, -1, 6, 8, 4, 11, 8, 6, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 3, 6,
        11, 3, 0, 6, 0, 4, 6, -1, -1, -1, -1, -1, -1, -1, 8, 6, 11, 8, 4, 6, 9, 0, 1, -1, -1, -1, -1, -1, -1, -1, 9, 4,
        6, 9, 6, 3, 9, 3, 1, 11, 3, 6, -1, -1, -1, -1, 6, 8, 4, 6, 11, 8, 2, 10, 1, -1, -1, -1, -1, -1, -1, -1, 1, 2,
        10, 3, 0, 11, 0, 6, 11, 0, 4, 6, -1, -1, -1, -1, 4, 11, 8, 4, 6, 11, 0, 2, 9, 2, 10, 9, -1, -1, -1, -1, 10, 9,
        3, 10, 3, 2, 9, 4, 3, 11, 3, 6, 4, 6, 3, -1, 8, 2, 3, 8, 4, 2, 4, 6, 2, -1, -1, -1, -1, -1, -1, -1, 0, 4, 2, 4,
        6, 2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 9, 0, 2, 3, 4, 2, 4, 6, 4, 3, 8, -1, -1, -1, -1, 1, 9, 4, 1, 4,
        2, 2, 4, 6, -1, -1, -1, -1, -1, -1, -1, 8, 1, 3, 8, 6, 1, 8, 4, 6, 6, 10, 1, -1, -1, -1, -1, 10, 1, 0, 10, 0, 6,
        6, 0, 4, -1, -1, -1, -1, -1, -1, -1, 4, 6, 3, 4, 3, 8, 6, 10, 3, 0, 3, 9, 10, 9, 3, -1, 10, 9, 4, 6, 10, 4, -1,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 9, 5, 7, 6, 11, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 8, 3, 4, 9, 5,
        11, 7, 6, -1, -1, -1, -1, -1, -1, -1, 5, 0, 1, 5, 4, 0, 7, 6, 11, -1, -1, -1, -1, -1, -1, -1, 11, 7, 6, 8, 3, 4,
        3, 5, 4, 3, 1, 5, -1, -1, -1, -1, 9, 5, 4, 10, 1, 2, 7, 6, 11, -1, -1, -1, -1, -1, -1, -1, 6, 11, 7, 1, 2, 10,
        0, 8, 3, 4, 9, 5, -1, -1, -1, -1, 7, 6, 11, 5, 4, 10, 4, 2, 10, 4, 0, 2, -1, -1, -1, -1, 3, 4, 8, 3, 5, 4, 3, 2,
        5, 10, 5, 2, 11, 7, 6, -1, 7, 2, 3, 7, 6, 2, 5, 4, 9, -1, -1, -1, -1, -1, -1, -1, 9, 5, 4, 0, 8, 6, 0, 6, 2, 6,
        8, 7, -1, -1, -1, -1, 3, 6, 2, 3, 7, 6, 1, 5, 0, 5, 4, 0, -1, -1, -1, -1, 6, 2, 8, 6, 8, 7, 2, 1, 8, 4, 8, 5, 1,
        5, 8, -1, 9, 5, 4, 10, 1, 6, 1, 7, 6, 1, 3, 7, -1, -1, -1, -1, 1, 6, 10, 1, 7, 6, 1, 0, 7, 8, 7, 0, 9, 5, 4, -1,
        4, 0, 10, 4, 10, 5, 0, 3, 10, 6, 10, 7, 3, 7, 10, -1, 7, 6, 10, 7, 10, 8, 5, 4, 10, 4, 8, 10, -1, -1, -1, -1, 6,
        9, 5, 6, 11, 9, 11, 8, 9, -1, -1, -1, -1, -1, -1, -1, 3, 6, 11, 0, 6, 3, 0, 5, 6, 0, 9, 5, -1, -1, -1, -1, 0,
        11, 8, 0, 5, 11, 0, 1, 5, 5, 6, 11, -1, -1, -1, -1, 6, 11, 3, 6, 3, 5, 5, 3, 1, -1, -1, -1, -1, -1, -1, -1, 1,
        2, 10, 9, 5, 11, 9, 11, 8, 11, 5, 6, -1, -1, -1, -1, 0, 11, 3, 0, 6, 11, 0, 9, 6, 5, 6, 9, 1, 2, 10, -1, 11, 8,
        5, 11, 5, 6, 8, 0, 5, 10, 5, 2, 0, 2, 5, -1, 6, 11, 3, 6, 3, 5, 2, 10, 3, 10, 5, 3, -1, -1, -1, -1, 5, 8, 9, 5,
        2, 8, 5, 6, 2, 3, 8, 2, -1, -1, -1, -1, 9, 5, 6, 9, 6, 0, 0, 6, 2, -1, -1, -1, -1, -1, -1, -1, 1, 5, 8, 1, 8, 0,
        5, 6, 8, 3, 8, 2, 6, 2, 8, -1, 1, 5, 6, 2, 1, 6, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 3, 6, 1, 6, 10, 3,
        8, 6, 5, 6, 9, 8, 9, 6, -1, 10, 1, 0, 10, 0, 6, 9, 5, 0, 5, 6, 0, -1, -1, -1, -1, 0, 3, 8, 5, 6, 10, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, -1, 10, 5, 6, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 11, 5, 10, 7, 5, 11,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 11, 5, 10, 11, 7, 5, 8, 3, 0, -1, -1, -1, -1, -1, -1, -1, 5, 11, 7, 5,
        10, 11, 1, 9, 0, -1, -1, -1, -1, -1, -1, -1, 10, 7, 5, 10, 11, 7, 9, 8, 1, 8, 3, 1, -1, -1, -1, -1, 11, 1, 2,
        11, 7, 1, 7, 5, 1, -1, -1, -1, -1, -1, -1, -1, 0, 8, 3, 1, 2, 7, 1, 7, 5, 7, 2, 11, -1, -1, -1, -1, 9, 7, 5, 9,
        2, 7, 9, 0, 2, 2, 11, 7, -1, -1, -1, -1, 7, 5, 2, 7, 2, 11, 5, 9, 2, 3, 2, 8, 9, 8, 2, -1, 2, 5, 10, 2, 3, 5, 3,
        7, 5, -1, -1, -1, -1, -1, -1, -1, 8, 2, 0, 8, 5, 2, 8, 7, 5, 10, 2, 5, -1, -1, -1, -1, 9, 0, 1, 5, 10, 3, 5, 3,
        7, 3, 10, 2, -1, -1, -1, -1, 9, 8, 2, 9, 2, 1, 8, 7, 2, 10, 2, 5, 7, 5, 2, -1, 1, 3, 5, 3, 7, 5, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, 0, 8, 7, 0, 7, 1, 1, 7, 5, -1, -1, -1, -1, -1, -1, -1, 9, 0, 3, 9, 3, 5, 5, 3, 7, -1,
        -1, -1, -1, -1, -1, -1, 9, 8, 7, 5, 9, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 5, 8, 4, 5, 10, 8, 10, 11, 8,
        -1, -1, -1, -1, -1, -1, -1, 5, 0, 4, 5, 11, 0, 5, 10, 11, 11, 3, 0, -1, -1, -1, -1, 0, 1, 9, 8, 4, 10, 8, 10,
        11, 10, 4, 5, -1, -1, -1, -1, 10, 11, 4, 10, 4, 5, 11, 3, 4, 9, 4, 1, 3, 1, 4, -1, 2, 5, 1, 2, 8, 5, 2, 11, 8,
        4, 5, 8, -1, -1, -1, -1, 0, 4, 11, 0, 11, 3, 4, 5, 11, 2, 11, 1, 5, 1, 11, -1, 0, 2, 5, 0, 5, 9, 2, 11, 5, 4, 5,
        8, 11, 8, 5, -1, 9, 4, 5, 2, 11, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 5, 10, 3, 5, 2, 3, 4, 5, 3, 8, 4,
        -1, -1, -1, -1, 5, 10, 2, 5, 2, 4, 4, 2, 0, -1, -1, -1, -1, -1, -1, -1, 3, 10, 2, 3, 5, 10, 3, 8, 5, 4, 5, 8, 0,
        1, 9, -1, 5, 10, 2, 5, 2, 4, 1, 9, 2, 9, 4, 2, -1, -1, -1, -1, 8, 4, 5, 8, 5, 3, 3, 5, 1, -1, -1, -1, -1, -1,
        -1, -1, 0, 4, 5, 1, 0, 5, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 8, 4, 5, 8, 5, 3, 9, 0, 5, 0, 3, 5, -1, -1,
        -1, -1, 9, 4, 5, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 11, 7, 4, 9, 11, 9, 10, 11, -1, -1, -1,
        -1, -1, -1, -1, 0, 8, 3, 4, 9, 7, 9, 11, 7, 9, 10, 11, -1, -1, -1, -1, 1, 10, 11, 1, 11, 4, 1, 4, 0, 7, 4, 11,
        -1, -1, -1, -1, 3, 1, 4, 3, 4, 8, 1, 10, 4, 7, 4, 11, 10, 11, 4, -1, 4, 11, 7, 9, 11, 4, 9, 2, 11, 9, 1, 2, -1,
        -1, -1, -1, 9, 7, 4, 9, 11, 7, 9, 1, 11, 2, 11, 1, 0, 8, 3, -1, 11, 7, 4, 11, 4, 2, 2, 4, 0, -1, -1, -1, -1, -1,
        -1, -1, 11, 7, 4, 11, 4, 2, 8, 3, 4, 3, 2, 4, -1, -1, -1, -1, 2, 9, 10, 2, 7, 9, 2, 3, 7, 7, 4, 9, -1, -1, -1,
        -1, 9, 10, 7, 9, 7, 4, 10, 2, 7, 8, 7, 0, 2, 0, 7, -1, 3, 7, 10, 3, 10, 2, 7, 4, 10, 1, 10, 0, 4, 0, 10, -1, 1,
        10, 2, 8, 7, 4, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4, 9, 1, 4, 1, 7, 7, 1, 3, -1, -1, -1, -1, -1, -1, -1,
        4, 9, 1, 4, 1, 7, 0, 8, 1, 8, 7, 1, -1, -1, -1, -1, 4, 0, 3, 7, 4, 3, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 4,
        8, 7, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 9, 10, 8, 10, 11, 8, -1, -1, -1, -1, -1, -1, -1, -1,
        -1, -1, 3, 0, 9, 3, 9, 11, 11, 9, 10, -1, -1, -1, -1, -1, -1, -1, 0, 1, 10, 0, 10, 8, 8, 10, 11, -1, -1, -1, -1,
        -1, -1, -1, 3, 1, 10, 11, 3, 10, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 2, 11, 1, 11, 9, 9, 11, 8, -1, -1,
        -1, -1, -1, -1, -1, 3, 0, 9, 3, 9, 11, 1, 2, 9, 2, 11, 9, -1, -1, -1, -1, 0, 2, 11, 8, 0, 11, -1, -1, -1, -1,
        -1, -1, -1, -1, -1, -1, 3, 2, 11, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 3, 8, 2, 8, 10, 10, 8,
        9, -1, -1, -1, -1, -1, -1, -1, 9, 10, 2, 0, 9, 2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 2, 3, 8, 2, 8, 10, 0,
        1, 8, 1, 10, 8, -1, -1, -1, -1, 1, 10, 2, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 1, 3, 8, 9, 1, 8,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 9, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 3, 8,
        -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
        -1,
    ]
}
