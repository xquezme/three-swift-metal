import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Bark material parameters for generated trees.
@ThreeMemberwiseInit
public struct TreeMaterialParameters: Sendable {
    @ThreeInit(default: Color(0x4b3a2b))
    public var barkColor: Color
    @ThreeInit(default: Vector3(2.5, 0.4, 2.5))
    public var barkScale: Vector3
}

/// Creates the standard bark material used by generated trees.
@MainActor
public func createTreeMaterial(_ parameters: TreeMaterialParameters = TreeMaterialParameters()) -> MeshStandardMaterial
{
    let material = MeshStandardMaterial()
    material.color.copy(parameters.barkColor)
    material.roughness = 0.95
    material.metalness = 0
    return material
}

/// A procedural tree mesh generator using tapered tube branches.
///
/// ```js
/// const tree = new TreeGenerator().setSeed( 1 ).setLevels( 4 ).build();
/// ```
///
/// ```swift
/// let tree = TreeGenerator().setSeed(1).setLevels(4).build()
/// ```
@MainActor
public final class TreeGenerator {
    /// Generator defaults matching the Three.js parameter set.
    public struct Options: Sendable {
        public var seed: CGFloat = 1
        public var levels: Int = 4
        public var children: [Int] = [3, 12, 8]
        public var branchAngle: [CGFloat] = [38, 50, 58]
        public var angleVariance: CGFloat = 14
        public var lengthRatio: CGFloat = 0.62
        public var lengthVariance: CGFloat = 0
        public var branchLengthFalloff: CGFloat = 0
        public var trunkLength: CGFloat = 9
        public var trunkRadius: CGFloat = 0.42
        public var taper: CGFloat = 0.55
        public var taperCurve: CGFloat = 0.7
        public var rootFlare: CGFloat = 0.6
        public var flareFrac: CGFloat = 0.18
        public var radiusExponent: CGFloat = 2.3
        public var minRadius: CGFloat = 0.05
        public var minLength: CGFloat = 0.6
        public var droop: CGFloat = 0.05
        public var upPull: CGFloat = 0.3
        public var gnarl: [CGFloat] = [0.05, 0.16, 0.26, 0.32]
        public var radialSegments: Int = 6
        public var sectionLength: CGFloat = 1.3
        public var childStart: CGFloat = 0.12
        public var trunkClear: CGFloat = 0.25

        public init() {}
    }

    private struct Ring {
        var position: Vector3
        var tangent: Vector3
        var normal: Vector3
        var radius: CGFloat
    }

    private struct Tube {
        var rings: [Ring]
        var radial: Int
    }

    public static let defaults = Options()
    public var material: Material?
    public var parameters = Options()

    public init(material: Material? = nil) {
        self.material = material
    }

    @discardableResult public func setSeed(_ value: CGFloat) -> TreeGenerator {
        parameters.seed = value
        return self
    }
    @discardableResult public func setLevels(_ value: Int) -> TreeGenerator {
        parameters.levels = value
        return self
    }
    @discardableResult public func setChildren(_ value: [Int]) -> TreeGenerator {
        parameters.children = value
        return self
    }
    @discardableResult public func setBranchAngle(_ value: [CGFloat]) -> TreeGenerator {
        parameters.branchAngle = value
        return self
    }
    @discardableResult public func setAngleVariance(_ value: CGFloat) -> TreeGenerator {
        parameters.angleVariance = value
        return self
    }
    @discardableResult public func setLengthRatio(_ value: CGFloat) -> TreeGenerator {
        parameters.lengthRatio = value
        return self
    }
    @discardableResult public func setLengthVariance(_ value: CGFloat) -> TreeGenerator {
        parameters.lengthVariance = value
        return self
    }
    @discardableResult public func setBranchLengthFalloff(_ value: CGFloat) -> TreeGenerator {
        parameters.branchLengthFalloff = value
        return self
    }
    @discardableResult public func setTrunkLength(_ value: CGFloat) -> TreeGenerator {
        parameters.trunkLength = value
        return self
    }
    @discardableResult public func setTrunkRadius(_ value: CGFloat) -> TreeGenerator {
        parameters.trunkRadius = value
        return self
    }
    @discardableResult public func setTaper(_ value: CGFloat) -> TreeGenerator {
        parameters.taper = value
        return self
    }
    @discardableResult public func setTaperCurve(_ value: CGFloat) -> TreeGenerator {
        parameters.taperCurve = value
        return self
    }
    @discardableResult public func setRootFlare(_ value: CGFloat) -> TreeGenerator {
        parameters.rootFlare = value
        return self
    }
    @discardableResult public func setFlareFrac(_ value: CGFloat) -> TreeGenerator {
        parameters.flareFrac = value
        return self
    }
    @discardableResult public func setRadiusExponent(_ value: CGFloat) -> TreeGenerator {
        parameters.radiusExponent = value
        return self
    }
    @discardableResult public func setMinRadius(_ value: CGFloat) -> TreeGenerator {
        parameters.minRadius = value
        return self
    }
    @discardableResult public func setMinLength(_ value: CGFloat) -> TreeGenerator {
        parameters.minLength = value
        return self
    }
    @discardableResult public func setDroop(_ value: CGFloat) -> TreeGenerator {
        parameters.droop = value
        return self
    }
    @discardableResult public func setUpPull(_ value: CGFloat) -> TreeGenerator {
        parameters.upPull = value
        return self
    }
    @discardableResult public func setGnarl(_ value: [CGFloat]) -> TreeGenerator {
        parameters.gnarl = value
        return self
    }
    @discardableResult public func setRadialSegments(_ value: Int) -> TreeGenerator {
        parameters.radialSegments = value
        return self
    }
    @discardableResult public func setSectionLength(_ value: CGFloat) -> TreeGenerator {
        parameters.sectionLength = value
        return self
    }
    @discardableResult public func setChildStart(_ value: CGFloat) -> TreeGenerator {
        parameters.childStart = value
        return self
    }
    @discardableResult public func setTrunkClear(_ value: CGFloat) -> TreeGenerator {
        parameters.trunkClear = value
        return self
    }

    /// Builds a fresh tree mesh from the current parameters.
    public func build() -> Mesh {
        let p = parameters
        var random = TreeGenerator.makeRandom(p.seed)
        var tubes: [Tube] = []
        growBranch(
            &tubes,
            base: Vector3(),
            direction: Vector3(0, 1, 0),
            length: p.trunkLength,
            baseRadius: p.trunkRadius,
            level: 0,
            p: p,
            random: &random,
        )
        let geometry = TreeGenerator.createGeometry(tubes)
        geometry.computeBoundingSphere()
        let material = self.material ?? createTreeMaterial()
        let mesh = Mesh(geometry, material)
        mesh.name = "Tree"
        return mesh
    }

    private func growBranch(
        _ tubes: inout [Tube],
        base: Vector3,
        direction: Vector3,
        length: CGFloat,
        baseRadius: CGFloat,
        level: Int,
        p: Options,
        random: inout () -> CGFloat,
    ) {
        let sections = max(3, min(24, Int((length / p.sectionLength).rounded())))
        let radial = max(3, p.radialSegments - level)
        let step = length / CGFloat(sections)
        let gnarl = p.gnarl[min(level, p.gnarl.count - 1)]
        let start = level == 0 ? p.trunkClear : p.childStart
        var tangent = direction.clone()
        tangent.normalize()
        var normal = TreeGenerator.perpendicular(tangent)
        var rings: [Ring] = []
        var pos = base.clone()
        for section in 0...sections {
            let t = CGFloat(section) / CGFloat(sections)
            var radius = baseRadius * ((1 - p.taper) + p.taper * pow(1 - t, p.taperCurve))
            if level == 0 && p.rootFlare > 0 {
                let flare = max(0, (p.flareFrac - t) / p.flareFrac)
                radius *= 1 + p.rootFlare * flare * flare * flare
            }
            rings.append(Ring(position: pos.clone(), tangent: tangent.clone(), normal: normal.clone(), radius: radius))
            if section < sections {
                var next = tangent.clone()
                next.x += (random() * 2 - 1) * gnarl
                next.y += (random() * 2 - 1) * gnarl
                next.z += (random() * 2 - 1) * gnarl
                if level > 0 { next.y -= p.droop * step }
                next.normalize()
                TreeGenerator.transport(tangent, next, &normal)
                pos.addScaledVector(next, step)
                tangent = next
            }
        }
        tubes.append(Tube(rings: rings, radial: radial))
        if level >= p.levels - 1 || length < p.minLength { return }
        let n = p.children[min(level, p.children.count - 1)]
        let angle = p.branchAngle[min(level, p.branchAngle.count - 1)]
        let pipeDrop = pow(1 / CGFloat(n), 1 / p.radiusExponent)
        for i in 0..<n {
            let t = start + (CGFloat(i) + 0.5 + (random() - 0.5) * 0.6) / CGFloat(n) * (1 - start)
            let ring = TreeGenerator.ringAt(rings, t)
            let tilt = (angle + (random() * 2 - 1) * p.angleVariance) * .pi / 180
            let roll = CGFloat(i) * TreeGenerator.goldenAngle + (random() * 2 - 1) * 0.4
            var childDir = ring.tangent.clone()
            childDir.applyAxisAngle(ring.normal, tilt)
            childDir.applyAxisAngle(ring.tangent, roll)
            if p.upPull > 0 {
                childDir.lerp(Vector3(0, 1, 0), p.upPull)
                childDir.normalize()
            }
            let childBase = max(p.minRadius, min(baseRadius * pipeDrop, ring.radius))
            var childLength = length * p.lengthRatio * (1 - p.branchLengthFalloff * t)
            if p.lengthVariance > 0 { childLength *= 1 + (random() * 2 - 1) * p.lengthVariance }
            growBranch(
                &tubes,
                base: ring.position,
                direction: childDir,
                length: childLength,
                baseRadius: childBase,
                level: level + 1,
                p: p,
                random: &random,
            )
        }
    }

    private static let goldenAngle = CGFloat.pi * (3 - sqrt(5))

    private static func perpendicular(_ v: Vector3) -> Vector3 {
        let a = abs(v.x) < 0.9 ? Vector3(1, 0, 0) : Vector3(0, 1, 0)
        var out = Vector3()
        out.crossVectors(v, a)
        out.normalize()
        return out
    }

    private static func transport(_ t0: Vector3, _ t1: Vector3, _ n: inout Vector3) {
        var axis = Vector3()
        axis.crossVectors(t0, t1)
        let sinValue = axis.length()
        if sinValue < 1e-6 { return }
        axis.divideScalar(sinValue)
        n.applyAxisAngle(axis, atan2(sinValue, t0.dot(t1)))
    }

    private struct Frame {
        var position: Vector3
        var tangent: Vector3
        var normal: Vector3
        var radius: CGFloat
    }

    private static func ringAt(_ rings: [Ring], _ t: CGFloat) -> Frame {
        let f = max(0, min(0.999, t)) * CGFloat(rings.count - 1)
        let i = Int(floor(f))
        let frac = f - CGFloat(i)
        let a = rings[i]
        let b = rings[min(i + 1, rings.count - 1)]
        var outPos = a.position.clone()
        outPos.lerp(b.position, frac)
        var outTangent = a.tangent.clone()
        outTangent.lerp(b.tangent, frac)
        outTangent.normalize()
        var outNormal = a.normal.clone()
        outNormal.lerp(b.normal, frac)
        outNormal.normalize()
        return Frame(
            position: outPos,
            tangent: outTangent,
            normal: outNormal,
            radius: a.radius + (b.radius - a.radius) * frac,
        )
    }

    private static func createGeometry(_ tubes: [Tube]) -> BufferGeometry {
        var vertexCount = 0
        var indexCount = 0
        for tube in tubes {
            vertexCount += tube.rings.count * tube.radial
            indexCount += (tube.rings.count - 1) * tube.radial * 6
        }
        var positions: [CGFloat] = []
        var normals: [CGFloat] = []
        var indices: [Int] = []
        positions.reserveCapacity(vertexCount * 3)
        normals.reserveCapacity(vertexCount * 3)
        indices.reserveCapacity(indexCount)
        var binormal = Vector3()
        var vertexOffset = 0
        for tube in tubes {
            for ring in tube.rings {
                binormal.crossVectors(ring.tangent, ring.normal)
                for j in 0..<tube.radial {
                    let angle = CGFloat(j) / CGFloat(tube.radial) * CGFloat.pi * 2
                    let c = cos(angle)
                    let s = sin(angle)
                    let nx = c * ring.normal.x + s * binormal.x
                    let ny = c * ring.normal.y + s * binormal.y
                    let nz = c * ring.normal.z + s * binormal.z
                    positions.append(ring.position.x + nx * ring.radius)
                    positions.append(ring.position.y + ny * ring.radius)
                    positions.append(ring.position.z + nz * ring.radius)
                    normals.append(nx)
                    normals.append(ny)
                    normals.append(nz)
                }
            }
            for r in 0..<(tube.rings.count - 1) {
                let a = vertexOffset + r * tube.radial
                let b = a + tube.radial
                for j in 0..<tube.radial {
                    let nextIndex = (j + 1) % tube.radial
                    indices.append(a + j)
                    indices.append(b + nextIndex)
                    indices.append(b + j)
                    indices.append(a + j)
                    indices.append(a + nextIndex)
                    indices.append(b + nextIndex)
                }
            }
            vertexOffset += tube.rings.count * tube.radial
        }
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        geometry.setAttribute("normal", Float32BufferAttribute(normals, 3))
        geometry.setIndex(indices)
        geometry.computeBoundingSphere()
        return geometry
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
