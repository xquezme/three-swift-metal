import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Generates instanced city cars bucketed by body type.
///
/// ```js
/// const cars = new CarGenerator().build( cars );
/// ```
///
/// ```swift
/// let cars = CarGenerator().build(cars)
/// ```
@MainActor
public final class CarGenerator {
    /// A car placement and paint color.
    @ThreeMemberwiseInit
    public struct Car: Sendable {
        public var color: Color
        @ThreeInit(default: Matrix4())
        public var matrix: Matrix4
    }

    public static let defaults: [String: Any] = [:]
    public static let taxiColor: Int = 0xF5C518
    public var parameters: [String: Any] = [:]
    public var geometries: [String: BufferGeometry] = [:]
    public var materials: [String: Material] = [:]
    public var mesh: Group?

    public init(parameters: [String: Any] = [:]) {
        self.parameters = parameters
    }

    /// Builds or updates one instanced mesh per car body type.
    public func build(_ cars: [Car]) -> Group {
        if let mesh, mesh.children.contains(where: { ($0 as? InstancedMesh)?.instanceMatrix.count ?? 0 < cars.count }) {
            dispose()
        }
        var buckets: [String: [Car]] = [:]
        for (index, car) in cars.enumerated() {
            let type: String
            if car.color.getHex() == CarGenerator.taxiColor {
                type = "taxi"
            } else {
                let mixed = UInt32(truncatingIfNeeded: index) &* 2_654_435_761
                type = mixed % 100 < 42 ? "suv" : "sedan"
            }
            buckets[type, default: []].append(car)
        }
        let group: Group
        if let mesh {
            group = mesh
        } else {
            group = Group()
            group.name = "Cars"
            mesh = group
        }
        for child in group.children.compactMap({ $0 as? InstancedMesh }) {
            updateInstances(child, [])
        }
        for type in buckets.keys.sorted() {
            guard let instances = buckets[type] else { continue }
            if geometries[type] == nil {
                geometries[type] = CarGenerator.buildCarGeometry(type: type)
            }
            if materials[type] == nil {
                materials[type] = CarGenerator.createMaterial(type: type)
            }
            guard let geometry = geometries[type], let material = materials[type] else { continue }
            let existing = group.children.compactMap { $0 as? InstancedMesh }.first { $0.geometry === geometry }
            let carMesh: InstancedMesh
            if let existing {
                carMesh = existing
            } else {
                carMesh = createInstances(geometry, material, max(cars.count, 1), "Car")
                let paint = InstancedBufferAttribute(
                    TypedArray(kind: .float32, length: carMesh.instanceMatrix.count * 3),
                    3,
                )
                geometry.setAttribute("paintColor", paint)
                group.add(carMesh)
            }
            if let paint = geometry.attributes["paintColor"] as? InstancedBufferAttribute {
                for (index, car) in instances.enumerated() {
                    let offset = index * 3
                    paint.array.setElement(at: offset, car.color.r)
                    paint.array.setElement(at: offset + 1, car.color.g)
                    paint.array.setElement(at: offset + 2, car.color.b)
                }
                paint.needsUpdate = true
            }
            let matrices = instances.map(\.matrix)
            for (index, car) in instances.enumerated() {
                carMesh.setColorAt(index, car.color)
            }
            carMesh.instanceColor?.needsUpdate = true
            updateInstances(carMesh, matrices)
        }
        return group
    }

    /// Releases generated geometry, materials, and meshes.
    public func dispose() {
        for geometry in geometries.values { geometry.dispose() }
        geometries.removeAll()
        mesh?.traverse { object in
            (object as? Mesh)?.dispose()
        }
        for material in materials.values { material.dispose() }
        materials.removeAll()
        mesh = nil
    }

    private static func createMaterial(type: String) -> Material {
        let material = MeshStandardMaterial()
        material.metalness = 0.25
        material.roughness = 0.32
        material.vertexColors = true
        return material
    }

    private static func buildCarGeometry(type: String) -> BufferGeometry {
        let suv = type == "suv"
        let bodyWidth: CGFloat = suv ? 1.95 : 1.8
        let bodyHeight: CGFloat = suv ? 1.1 : 0.75
        let bodyLength: CGFloat = suv ? 4.6 : 4.5
        let bodyY: CGFloat = suv ? 0.95 : 0.65
        var parts: [BufferGeometry] = []
        let body = BoxGeometry(bodyWidth, bodyHeight, bodyLength)
        body.translate(0, bodyY, 0)
        parts.append(body)
        let cabin = BoxGeometry(suv ? 1.7 : 1.55, suv ? 0.8 : 0.65, suv ? 2.4 : 2.2)
        cabin.translate(0, suv ? 1.65 : 1.2, -0.15)
        parts.append(cabin)
        let wheelRadius: CGFloat = suv ? 0.39 : 0.35
        let wheelZ: CGFloat = suv ? 1.4 : 1.38
        let wheelX: CGFloat = suv ? 0.87 : 0.83
        for x in [-wheelX, wheelX] {
            for z in [-wheelZ, wheelZ] {
                let wheel = CylinderGeometry(wheelRadius, wheelRadius, 0.26, 10)
                wheel.rotateZ(CGFloat.pi / 2)
                wheel.translate(x, wheelRadius, z)
                parts.append(wheel)
            }
        }
        if type == "taxi" {
            let sign = BoxGeometry(0.7, 0.18, 0.26)
            sign.translate(0, 1.56, 0)
            parts.append(sign)
        }
        let merged = BufferGeometryUtils.mergeGeometries(parts) ?? body
        merged.computeBoundingSphere()
        return merged
    }
}
