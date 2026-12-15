import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Generates instanced city pedestrians in walk and stand poses.
///
/// ```js
/// const people = new PersonGenerator().build( placements );
/// ```
///
/// ```swift
/// let people = PersonGenerator().build(placements)
/// ```
@MainActor
public final class PersonGenerator {
    /// Generator parameters.
    public struct Options: Sendable {
        public var height: CGFloat = 1.75

        public init() {}
    }

    public static let defaults = Options()
    public var parameters: Options
    public var material: Material?
    public var geometries: [String: BufferGeometry]?
    public var mesh: Group?

    public init(parameters: Options = Options()) {
        self.parameters = parameters
    }

    @discardableResult public func setHeight(_ value: CGFloat) -> PersonGenerator {
        parameters.height = value
        return self
    }

    /// Builds or updates pedestrian instances for the given placements.
    public func build(_ placements: [Matrix4]) -> Group {
        if let mesh, let first = mesh.children.first as? InstancedMesh, placements.count > first.instanceMatrix.count {
            dispose()
        }
        if material == nil {
            let standard = MeshStandardMaterial()
            standard.color = Color(0x808080)
            standard.roughness = 0.7
            standard.metalness = 0
            standard.vertexColors = true
            material = standard
        }
        if geometries == nil {
            geometries = [
                "walk": PersonGenerator.buildGeometry(height: parameters.height, walking: true),
                "stand": PersonGenerator.buildGeometry(height: parameters.height, walking: false),
            ]
        }
        var buckets: [String: (matrices: [Matrix4], seeds: [CGFloat])] = [
            "walk": ([], []),
            "stand": ([], []),
        ]
        for (index, placement) in placements.enumerated() {
            let h1 = CGFloat((UInt32(truncatingIfNeeded: index) &* 2_654_435_761) % 1000) / 1000
            let h2 = CGFloat((UInt32(truncatingIfNeeded: index) &* 1_597_334_677) % 1000) / 1000
            let h3 = CGFloat((UInt32(truncatingIfNeeded: index) &* 3_812_015_801) % 1000) / 1000
            let scale = 0.92 + h2 * 0.15
            let width = scale * (0.9 + h3 * 0.2)
            var scaleMatrix = Matrix4()
            scaleMatrix.makeScale(width, scale, width)
            var posed = placement.clone()
            posed.multiply(scaleMatrix)
            let pose = h1 < 0.65 ? "walk" : "stand"
            buckets[pose]?.matrices.append(posed)
            buckets[pose]?.seeds.append(CGFloat(index))
        }
        if mesh == nil {
            let group = Group()
            group.name = "People"
            if let material, let geometries {
                let walk = createInstances(
                    geometries["walk"] ?? BufferGeometry(),
                    material,
                    max(placements.count, 1),
                    "People",
                )
                let stand = createInstances(
                    geometries["stand"] ?? BufferGeometry(),
                    material,
                    max(placements.count, 1),
                    "People",
                )
                for instance in [walk, stand] {
                    instance.geometry.setAttribute(
                        "personSeed",
                        InstancedBufferAttribute(
                            TypedArray(kind: .float32, length: instance.instanceMatrix.count),
                            1,
                        ),
                    )
                    if instance.geometry.attributes["partId"] == nil {
                        let count = instance.geometry.attributes["position"]?.count ?? 0
                        instance.geometry.setAttribute(
                            "partId",
                            Float32BufferAttribute([CGFloat](repeating: 0, count: count), 1),
                        )
                    }
                }
                group.add(walk)
                group.add(stand)
            }
            mesh = group
        }
        guard let mesh else { return Group() }
        for (index, pose) in ["walk", "stand"].enumerated() {
            guard index < mesh.children.count, let instance = mesh.children[index] as? InstancedMesh else { continue }
            if let seedAttribute = instance.geometry.attributes["personSeed"] as? InstancedBufferAttribute {
                let seeds = buckets[pose]?.seeds ?? []
                for (i, seed) in seeds.enumerated() {
                    seedAttribute.array.setElement(at: i, seed)
                }
                seedAttribute.needsUpdate = true
            }
            updateInstances(instance, buckets[pose]?.matrices ?? [])
        }
        return mesh
    }

    /// Releases generated geometry, material, and mesh resources.
    public func dispose() {
        if let geometries {
            for geometry in geometries.values {
                geometry.dispose()
            }
        }
        mesh?.traverse { ($0 as? Mesh)?.dispose() }
        material?.dispose()
        geometries = nil
        material = nil
        mesh = nil
    }

    private static func buildGeometry(height: CGFloat, walking: Bool) -> BufferGeometry {
        let scale = height / 1.75
        var parts: [BufferGeometry] = []
        let torso = BoxGeometry(0.42 * scale, 0.56 * scale, 0.24 * scale)
        torso.translate(0, 1.22 * scale, 0)
        parts.append(torso)
        let head = SphereGeometry(0.11 * scale, 12, 8)
        head.translate(0, 1.62 * scale, 0)
        parts.append(head)
        let legLength: CGFloat = 0.78 * scale
        for side in [-1.0, 1.0] as [CGFloat] {
            let leg = BoxGeometry(0.14 * scale, legLength, 0.16 * scale)
            let swing: CGFloat = walking ? (side > 0 ? 0.12 : -0.12) : 0
            leg.rotateX(swing)
            leg.translate(side * 0.12 * scale, legLength * 0.5, 0)
            parts.append(leg)
            let arm = BoxGeometry(0.10 * scale, 0.52 * scale, 0.12 * scale)
            arm.rotateX(walking ? (side > 0 ? -0.18 : 0.18) : 0)
            arm.translate(side * 0.28 * scale, 1.24 * scale, 0)
            parts.append(arm)
        }
        let merged = BufferGeometryUtils.mergeGeometries(parts) ?? torso
        let count = merged.attributes["position"]?.count ?? 0
        merged.setAttribute("partId", Float32BufferAttribute([CGFloat](repeating: 1, count: count), 1))
        merged.computeBoundingSphere()
        return merged
    }
}
