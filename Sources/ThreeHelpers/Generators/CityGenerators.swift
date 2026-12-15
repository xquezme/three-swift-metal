import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Shared helpers for procedural city generators.
public enum CityGeneratorUtils: Sendable {
    /// Ensures a geometry is indexed and tags each vertex with a part identifier.
    @MainActor
    public static func part(_ geometry: BufferGeometry, _ id: Int) -> BufferGeometry {
        let geometry = geometry.index != nil ? geometry : BufferGeometryUtils.mergeVertices(geometry)
        guard let position = geometry.attributes["position"] else { return geometry }
        let values = [CGFloat](repeating: CGFloat(id), count: position.count)
        geometry.setAttribute("partId", Float32BufferAttribute(values, 1))
        return geometry
    }
}

@MainActor
private func coloredPart(_ geometry: BufferGeometry, _ id: Int, _ hex: Int) -> BufferGeometry {
    let geometry = CityGeneratorUtils.part(geometry, id)
    let color = Color(hex)
    guard let position = geometry.attributes["position"] else { return geometry }
    var values: [CGFloat] = []
    values.reserveCapacity(position.count * 3)
    for _ in 0..<position.count {
        values.append(color.r)
        values.append(color.g)
        values.append(color.b)
    }
    geometry.setAttribute("color", Float32BufferAttribute(values, 3))
    return geometry
}

/// Base class for generators that merge parts into one instanced mesh.
///
/// ```js
/// const generator = new InstancedMeshGenerator( parameters, createGeometry, createMaterial, 'Props' );
/// const mesh = generator.build( placements );
/// ```
///
/// ```swift
/// let generator = InstancedMeshGenerator(parameters: [:], createGeometry: { _ in BoxGeometry(1, 1, 1) }, createMaterial: { MeshStandardMaterial() }, name: "Props")
/// let mesh = generator.build(placements)
/// ```
@MainActor
open class InstancedMeshGenerator {
    /// The active generator parameters.
    public var parameters: [String: Any]
    /// The generated merged geometry.
    public var geometry: BufferGeometry?
    /// The generated material.
    public var material: Material?
    /// The generated instanced mesh.
    public var mesh: InstancedMesh?

    private let createGeometryClosure: ([String: Any]) -> BufferGeometry
    private let createMaterialClosure: () -> Material
    private let meshName: String
    private let receiveShadowEnabled: Bool
    private var parametersKey: String?

    /// Creates an instanced mesh generator.
    public init(
        parameters: [String: Any] = [:],
        createGeometry: @escaping ([String: Any]) -> BufferGeometry,
        createMaterial: @escaping () -> Material,
        name: String,
        receiveShadow: Bool = true,
    ) {
        self.parameters = parameters
        createGeometryClosure = createGeometry
        createMaterialClosure = createMaterial
        meshName = name
        receiveShadowEnabled = receiveShadow
    }

    /// Builds or updates the instanced mesh for the given placement matrices.
    open func build(_ placements: [Matrix4]) -> InstancedMesh {
        let key = parameters.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ";")
        if key != parametersKey || (mesh != nil && placements.count > (mesh?.instanceMatrix.count ?? 0)) {
            dispose()
            parametersKey = key
        }
        if geometry == nil { geometry = createGeometryClosure(parameters) }
        if material == nil { material = createMaterialClosure() }
        if mesh == nil {
            let capacity = Self.nextPowerOfTwo(max(1, placements.count))
            let created = InstancedMesh(geometry ?? BufferGeometry(), material ?? MeshStandardMaterial(), capacity)
            created.castShadow = true
            created.receiveShadow = receiveShadowEnabled
            created.name = meshName
            mesh = created
        }
        guard let mesh else { fatalError("InstancedMeshGenerator: mesh failed to build.") }
        mesh.count = placements.count
        mesh.visible = !placements.isEmpty
        for index in 0..<placements.count {
            mesh.setMatrixAt(index, placements[index])
        }
        mesh.instanceMatrix.needsUpdate = true
        mesh.boundingBox = nil
        mesh.computeBoundingSphere()
        return mesh
    }

    /// Releases generated geometry, material, and mesh resources.
    open func dispose() {
        geometry?.dispose()
        mesh?.dispose()
        material?.dispose()
        geometry = nil
        material = nil
        mesh = nil
    }

    private static func nextPowerOfTwo(_ value: Int) -> Int {
        var result = 1
        while result < value { result <<= 1 }
        return result
    }
}

@MainActor
private func floatParam(_ parameters: [String: Any], _ key: String, _ fallback: CGFloat) -> CGFloat {
    if let value = parameters[key] as? CGFloat { return value }
    if let value = parameters[key] as? Double { return CGFloat(value) }
    if let value = parameters[key] as? Int { return CGFloat(value) }
    return fallback
}

/// Generates instanced city benches from merged box parts.
///
/// ```js
/// const benches = new BenchGenerator( { length: 1.8 } );
/// const mesh = benches.build( placements );
/// ```
///
/// ```swift
/// let benches = BenchGenerator(parameters: ["length": CGFloat(1.8)])
/// let mesh = benches.build(placements)
/// ```
@MainActor
public final class BenchGenerator: InstancedMeshGenerator {
    /// Default bench dimensions.
    public static let defaults: [String: CGFloat] = [
        "length": 1.8, "depth": 0.55, "seatHeight": 0.45, "backHeight": 0.85,
    ]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let length = floatParam(parameters, "length", 1.8)
                let depth = floatParam(parameters, "depth", 0.55)
                let seatY = floatParam(parameters, "seatHeight", 0.45)
                let backY = floatParam(parameters, "backHeight", 0.85)
                let halfLength = length / 2
                let halfDepth = depth / 2
                let frontZ = halfDepth - 0.075
                let backZ = -frontZ
                let iron = 0x232322
                let wood = 0x8a6242
                var parts: [BufferGeometry] = []
                for side in [-CGFloat(1), CGFloat(1)] {
                    let x = side * (halfLength - 0.07)
                    let frontLeg = BoxGeometry(0.05, seatY, 0.06).translate(x, seatY / 2, frontZ)
                    let backLeg = BoxGeometry(0.05, backY, 0.06).translate(x, backY / 2, backZ)
                    let seatRail = BoxGeometry(0.06, 0.05, frontZ - backZ + 0.1).translate(x, seatY - 0.04, 0)
                    let armPost = BoxGeometry(0.05, 0.22, 0.05).translate(x, seatY + 0.11, frontZ)
                    let armRest = BoxGeometry(0.05, 0.05, frontZ - backZ + 0.06).translate(x, seatY + 0.22, 0)
                    let armCurl = BoxGeometry(0.05, 0.16, 0.05).rotateX(-0.6).translate(x, seatY + 0.18, frontZ + 0.07)
                    for geometry in [frontLeg, backLeg, seatRail, armPost, armRest, armCurl] {
                        parts.append(coloredPart(geometry, 1, iron))
                    }
                }
                let slatLength = length - 0.1
                let z0 = backZ + 0.02
                let z1 = frontZ - 0.02
                for index in 0..<5 {
                    let z = z0 + (z1 - z0) * (CGFloat(index) / 4)
                    parts.append(coloredPart(BoxGeometry(slatLength, 0.03, 0.07).translate(0, seatY, z), 0, wood))
                }
                for index in 0..<3 {
                    let t = CGFloat(index) / 2
                    let y = seatY + 0.13 + t * 0.27
                    let z = backZ + 0.01 - t * 0.06
                    parts.append(
                        coloredPart(BoxGeometry(slatLength, 0.09, 0.025).rotateX(0.18).translate(0, y, z), 0, wood)
                    )
                }
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(vertexColors: true, color: 0xffffff, roughness: 0.65, metalness: 0.5)
                )
            },
            name: "Benches",
        )
    }
}

/// Generates instanced fire hydrants from merged cylinder and sphere parts.
@MainActor
public final class HydrantGenerator: InstancedMeshGenerator {
    /// Default hydrant dimensions.
    public static let defaults: [String: CGFloat] = ["radius": 0.13, "height": 0.55]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let r = floatParam(parameters, "radius", 0.13)
                let h = floatParam(parameters, "height", 0.55)
                let body = 0xb85a38
                let cap = 0x8a8a80
                let footing = CylinderGeometry(r * 1.5, r * 1.7, 0.08, 12).translate(0, 0.04, 0)
                let barrel = CylinderGeometry(r, r * 1.1, h, 12).translate(0, 0.08 + h / 2, 0)
                let shoulder = CylinderGeometry(r * 0.65, r, 0.12, 12).translate(0, 0.69, 0)
                let dome = SphereGeometry(r * 0.65, 10, 4, 0, .pi * 2, 0, .pi / 2).translate(0, 0.75, 0)
                let nut = CylinderGeometry(0.05, 0.05, 0.07, 6).translate(0, 0.87, 0)
                let bonnetFlange = CylinderGeometry(r * 1.18, r * 1.18, 0.035, 12).translate(0, 0.645, 0)
                let baseFlange = CylinderGeometry(r * 1.28, r * 1.28, 0.04, 12).translate(0, 0.11, 0)
                let nozzleL = CylinderGeometry(0.06, 0.06, 0.12, 8).rotateZ(.pi / 2).translate(-(r + 0.03), 0.45, 0)
                let capL = CylinderGeometry(0.07, 0.07, 0.025, 8).rotateZ(.pi / 2).translate(-(r + 0.102), 0.45, 0)
                let nozzleR = CylinderGeometry(0.06, 0.06, 0.12, 8).rotateZ(.pi / 2).translate(r + 0.03, 0.45, 0)
                let capR = CylinderGeometry(0.07, 0.07, 0.025, 8).rotateZ(.pi / 2).translate(r + 0.102, 0.45, 0)
                let pumper = CylinderGeometry(0.075, 0.075, 0.12, 8).rotateX(.pi / 2).translate(0, 0.4, r + 0.03)
                let pumperCap = CylinderGeometry(0.085, 0.085, 0.025, 8).rotateX(.pi / 2).translate(0, 0.4, r + 0.102)
                let parts = [
                    coloredPart(footing, 0, body), coloredPart(barrel, 0, body), coloredPart(shoulder, 0, body),
                    coloredPart(dome, 0, body), coloredPart(bonnetFlange, 0, body), coloredPart(baseFlange, 0, body),
                    coloredPart(nozzleL, 0, body), coloredPart(nozzleR, 0, body), coloredPart(pumper, 0, body),
                    coloredPart(capL, 1, cap), coloredPart(capR, 1, cap), coloredPart(pumperCap, 1, cap),
                    coloredPart(nut, 1, cap),
                ]
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(vertexColors: true, color: 0xffffff, roughness: 0.6, metalness: 0.3)
                )
            },
            name: "Hydrants",
        )
    }
}

@MainActor
private func strut(_ a: Vector3, _ b: Vector3, _ radius: CGFloat, _ segments: CGFloat = 6) -> BufferGeometry {
    var direction = Vector3()
    direction.subVectors(b, a)
    let length = direction.length()
    direction.normalize()
    var quaternion = Quaternion()
    quaternion.setFromUnitVectors(Vector3(0, 1, 0), direction)
    return CylinderGeometry(radius, radius, length, segments)
        .applyQuaternion(quaternion)
        .translate((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
}

/// Generates instanced streetlights from merged base, pole, arm, head, and lens parts.
@MainActor
public final class StreetlightGenerator: InstancedMeshGenerator {
    /// Default streetlight dimensions.
    public static let defaults: [String: CGFloat] = ["height": 9, "reach": 2.4, "radius": 0.1]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let h = floatParam(parameters, "height", 9)
                let reach = floatParam(parameters, "reach", 2.4)
                let radius = floatParam(parameters, "radius", 0.1)
                let base = CylinderGeometry(0.18, 0.22, 0.6, 8).translate(0, 0.3, 0)
                let pole = CylinderGeometry(radius, radius * 1.7, h, 8).translate(0, h / 2, 0)
                let armBase = Vector3(0, h - 0.4, 0)
                let armKnee = Vector3(0, h + 0.5, reach * 0.35)
                let armEnd = Vector3(0, h + 0.2, reach)
                let arm =
                    BufferGeometryUtils.mergeGeometries([
                        strut(armBase, armKnee, 0.07),
                        strut(armKnee, armEnd, 0.06),
                    ]) ?? BufferGeometry()
                let head = BoxGeometry(0.26, 0.16, 0.7).translate(armEnd.x, armEnd.y - 0.05, armEnd.z + 0.2)
                let lens = BoxGeometry(0.2, 0.05, 0.5).translate(armEnd.x, armEnd.y - 0.14, armEnd.z + 0.2)
                let parts = [
                    coloredPart(base, 0, 0x40433d), coloredPart(pole, 0, 0x40433d),
                    coloredPart(arm, 0, 0x40433d), coloredPart(head, 0, 0x40433d),
                    coloredPart(lens, 1, 0xfff0cc),
                ]
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(
                        vertexColors: true,
                        color: 0xffffff,
                        roughness: 0.5,
                        metalness: 0.7,
                        emissive: 0x332b1b,
                    )
                )
            },
            name: "Streetlights",
            receiveShadow: false,
        )
    }
}

/// Generates instanced traffic lights with colored lens discs.
@MainActor
public final class TrafficlightGenerator: InstancedMeshGenerator {
    /// Default traffic light dimensions.
    public static let defaults: [String: CGFloat] = ["height": 6.5, "reach": 5.5, "radius": 0.14]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let h = floatParam(parameters, "height", 6.5)
                let reach = floatParam(parameters, "reach", 5.5)
                let radius = floatParam(parameters, "radius", 0.14)
                let armY = h - 0.3
                let metal = 0x233029
                let base = CylinderGeometry(0.2, 0.26, 0.5, 8).translate(0, 0.25, 0)
                let pole = CylinderGeometry(radius, radius * 1.2, h, 8).translate(0, h / 2, 0)
                let arm = CylinderGeometry(0.07, 0.1, reach, 8).rotateX(.pi / 2).translate(0, armY, reach / 2)
                let pedBox = BoxGeometry(0.4, 0.42, 0.2).translate(0, 2.6, radius + 0.1)
                let headZ = reach - 0.6
                let headY = armY - 1.05
                let housing = BoxGeometry(0.36, 0.95, 0.32).translate(0, headY, headZ)
                let dropLen = armY - (headY + 0.475)
                let drop = CylinderGeometry(0.05, 0.05, dropLen, 6).translate(0, headY + 0.475 + dropLen / 2, headZ)
                let lensZ = headZ - 0.19
                @MainActor func lens(_ y: CGFloat, _ z: CGFloat, _ id: Int) -> BufferGeometry {
                    coloredPart(
                        CylinderGeometry(0.13, 0.13, 0.08, 12).rotateX(.pi / 2).translate(0, y, z),
                        id,
                        id == 1 ? 0x3a0a06 : (id == 2 ? 0x402608 : 0x2bd24b),
                    )
                }
                let parts = [
                    coloredPart(base, 0, metal), coloredPart(pole, 0, metal), coloredPart(arm, 0, metal),
                    coloredPart(drop, 0, metal), coloredPart(pedBox, 0, metal), coloredPart(housing, 0, metal),
                    lens(headY + 0.28, lensZ, 1), lens(headY, lensZ, 2), lens(headY - 0.28, lensZ, 3),
                ]
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(vertexColors: true, color: 0xffffff, roughness: 0.5, metalness: 0.7)
                )
            },
            name: "Trafficlights",
        )
    }
}

/// Generates instanced trash cans with merged drum, rim, foot, bag, and mound parts.
@MainActor
public final class TrashcanGenerator: InstancedMeshGenerator {
    /// Default trash can dimensions.
    public static let defaults: [String: CGFloat] = ["radius": 0.28, "height": 0.8]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let r = floatParam(parameters, "radius", 0.28)
                let h = floatParam(parameters, "height", 0.8)
                let drum = CylinderGeometry(r, r * 0.92, h, 16, 1, true).translate(0, h / 2, 0)
                let rim = CylinderGeometry(r + 0.03, r + 0.03, 0.07, 16).translate(0, h, 0)
                let foot = CylinderGeometry(r * 0.92, r * 0.86, 0.06, 16).translate(0, 0.03, 0)
                let bag = CylinderGeometry(r * 0.86, r * 0.7, h * 0.9, 12).translate(0, h * 0.5, 0)
                let mound = IcosahedronGeometry(r * 0.82, 1).scale(1, 0.55, 1).translate(0.02, h + 0.02, -0.01)
                let parts = [
                    coloredPart(drum, 0, 0x101210), coloredPart(rim, 1, 0x39543a),
                    coloredPart(foot, 1, 0x39543a), coloredPart(bag, 2, 0x24221d),
                    coloredPart(mound, 2, 0xa89e88),
                ]
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(vertexColors: true, color: 0xffffff, roughness: 0.55, metalness: 0.5)
                )
            },
            name: "Trashcans",
        )
    }
}

/// Creates a reusable instanced mesh with power-of-two capacity.
@MainActor
public func createInstances(
    _ geometry: BufferGeometry,
    _ material: Material,
    _ count: Int,
    _ name: String,
) -> InstancedMesh {
    var capacity = 1
    while capacity < max(1, count) { capacity <<= 1 }
    let mesh = InstancedMesh(geometry, material, capacity)
    mesh.castShadow = true
    mesh.receiveShadow = true
    mesh.name = name
    return mesh
}

/// Updates instance transforms, visibility, and bounds for a placement list.
@MainActor
public func updateInstances(_ mesh: InstancedMesh, _ placements: [Matrix4]) {
    mesh.count = placements.count
    mesh.visible = !placements.isEmpty
    for index in 0..<placements.count {
        mesh.setMatrixAt(index, placements[index])
    }
    mesh.instanceMatrix.needsUpdate = true
    mesh.boundingBox = nil
    mesh.computeBoundingSphere()
}

@MainActor
private func roundedRect(_ width: CGFloat, _ depth: CGFloat, _ radius: CGFloat) -> Shape {
    let w = width / 2
    let d = depth / 2
    let r = min(radius, w, d)
    let shape = Shape()
    shape.moveTo(-w + r, -d)
    shape.lineTo(w - r, -d)
    shape.quadraticCurveTo(w, -d, w, -d + r)
    shape.lineTo(w, d - r)
    shape.quadraticCurveTo(w, d, w - r, d)
    shape.lineTo(-w + r, d)
    shape.quadraticCurveTo(-w, d, -w, d - r)
    shape.lineTo(-w, -d + r)
    shape.quadraticCurveTo(-w, -d, -w + r, -d)
    return shape
}

@MainActor
private func extrudeUp(_ shape: Shape, _ height: CGFloat) -> ExtrudeGeometry {
    let geometry = ExtrudeGeometry([shape], .init(curveSegments: 6, depth: height, bevelEnabled: false))
    geometry.rotateX(-CGFloat.pi / 2)
    return geometry
}

/// Generates instanced sidewalk slabs and curb rings from extruded rounded rectangles.
///
/// ```js
/// const sidewalks = new SidewalkGenerator( { width: 90, depth: 60 } );
/// const mesh = sidewalks.build( placements );
/// ```
///
/// ```swift
/// let sidewalks = SidewalkGenerator(parameters: ["width": CGFloat(90), "depth": CGFloat(60)])
/// let mesh = sidewalks.build(placements)
/// ```
@MainActor
public final class SidewalkGenerator {
    /// Default sidewalk dimensions.
    public static let defaults: [String: CGFloat] = [
        "width": 90, "depth": 60, "height": 0.5, "radius": 5, "curbWidth": 0.13, "curbLip": 0.01,
    ]
    /// The active parameters.
    public var parameters: [String: Any]
    /// The slab material.
    public var material: Material?
    /// The curb material.
    public var curbMaterial: Material?
    /// The group containing slab and curb instanced meshes.
    public var mesh: Group?
    private var parametersKey: String?

    public init(parameters: [String: Any] = [:]) {
        self.parameters = parameters
    }

    /// Builds or updates sidewalk and curb instances.
    public func build(_ placements: [Matrix4]) -> Group {
        let key = parameters.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ";")
        if key != parametersKey {
            dispose()
            parametersKey = key
        }
        if material == nil {
            material = MeshStandardMaterial(parameters: .init(color: 0x7B7B72, roughness: 0.92))
        }
        if curbMaterial == nil {
            curbMaterial = MeshStandardMaterial(parameters: .init(color: 0x515149, roughness: 0.72))
        }
        if mesh == nil {
            let width = floatParam(parameters, "width", 90)
            let depth = floatParam(parameters, "depth", 60)
            let height = floatParam(parameters, "height", 0.5)
            let radius = floatParam(parameters, "radius", 5)
            let curbWidth = floatParam(parameters, "curbWidth", 0.13)
            let curbLip = floatParam(parameters, "curbLip", 0.01)
            let innerRadius = max(0.5, radius - curbWidth)
            let slabShape = roundedRect(width - 2 * curbWidth + 0.06, depth - 2 * curbWidth + 0.06, innerRadius)
            let slabGeometry = extrudeUp(slabShape, height)
            let curbShape = roundedRect(width, depth, radius)
            let hole = roundedRect(width - 2 * curbWidth, depth - 2 * curbWidth, innerRadius)
            curbShape.holes.append(hole)
            let curbGeometry = extrudeUp(curbShape, height + curbLip)
            let slab = createInstances(slabGeometry, material ?? MeshStandardMaterial(), placements.count, "")
            let curb = createInstances(curbGeometry, curbMaterial ?? MeshStandardMaterial(), placements.count, "")
            slab.castShadow = false
            curb.castShadow = false
            let group = Group()
            group.name = "Sidewalk"
            group.add(slab)
            group.add(curb)
            mesh = group
        }
        if let children = mesh?.children {
            for case let child as InstancedMesh in children {
                updateInstances(child, placements)
            }
        }
        return mesh ?? Group()
    }

    /// Releases generated meshes and materials.
    public func dispose() {
        mesh?.traverse { object in
            if let instanced = object as? InstancedMesh {
                instanced.geometry.dispose()
                instanced.dispose()
            }
        }
        material?.dispose()
        curbMaterial?.dispose()
        material = nil
        curbMaterial = nil
        mesh = nil
    }
}

@MainActor
private func treeHash(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat {
    let s = sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453
    return s - floor(s)
}

@MainActor
private func leafClump(_ radius: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> BufferGeometry {
    let crownCenter = Vector3(0, 3.9, 0.1)
    let g = BufferGeometryUtils.mergeVertices(IcosahedronGeometry(radius, 1).scale(1, 0.82, 1))
    guard let position = g.attributes["position"] as? BufferAttribute else { return g }
    for index in 0..<position.count {
        let vx = position.getX(index)
        let vy = position.getY(index)
        let vz = position.getZ(index)
        let scale = 0.86 + treeHash(vx, vy, vz) * 0.3
        position.setXYZ(index, vx * scale, vy * scale, vz * scale)
    }
    g.translate(x, y, z)
    g.computeVertexNormals()
    guard let normal = g.attributes["normal"] as? BufferAttribute else { return g }
    for index in 0..<normal.count {
        var v = Vector3(position.getX(index), position.getY(index), position.getZ(index))
        v.sub(crownCenter)
        v.normalize()
        normal.setXYZ(
            index,
            normal.getX(index) * 0.45 + v.x * 0.55,
            normal.getY(index) * 0.45 + v.y * 0.55,
            normal.getZ(index) * 0.45 + v.z * 0.55,
        )
    }
    g.normalizeNormals()
    return g
}

/// Generates instanced street trees with trunks, branches, foliage clumps, and grates.
@MainActor
public final class StreetTreeGenerator: InstancedMeshGenerator {
    /// Default street tree dimensions.
    public static let defaults: [String: CGFloat] = ["trunkHeight": 2.6, "trunkRadius": 0.18]

    public init(parameters: [String: Any] = [:]) {
        super.init(
            parameters: parameters,
            createGeometry: { parameters in
                let r = floatParam(parameters, "trunkRadius", 0.18)
                let h = floatParam(parameters, "trunkHeight", 2.6)
                let soil = CylinderGeometry(0.24, 0.3, 0.05, 10).translate(0, 0.025, 0)
                let grate = RingGeometry(0.24, 0.62, 16, 4).rotateX(-CGFloat.pi / 2).translate(0, 0.045, 0)
                let rootFlare = CylinderGeometry(r * 1.15, r * 1.6, 0.22, 8).translate(0, 0.11, 0)
                let trunk = CylinderGeometry(r * 0.55, r * 1.1, h, 8).translate(0, h / 2, 0)
                var limbs: [BufferGeometry] = []
                let limbData: [(CGFloat, CGFloat, CGFloat)] = [
                    (0.5, 0.2, 1.5), (-0.45, -0.3, 1.4), (0.1, -0.55, 1.2), (-0.15, 0.5, 1.3),
                ]
                for (rx, rz, len) in limbData {
                    limbs.append(
                        CylinderGeometry(0.03, 0.07, len, 5)
                            .translate(0, len / 2, 0)
                            .rotateX(rx)
                            .rotateZ(rz)
                            .translate(0, h - 0.15, 0)
                    )
                }
                let clumps = [
                    leafClump(2.15, 0, 3.9, 0.1), leafClump(1.5, 1.15, 4.35, 0.5),
                    leafClump(1.45, -1.05, 3.55, -0.5), leafClump(1.3, 0.35, 4.75, -0.65),
                    leafClump(1.25, -0.35, 4.5, 0.9), leafClump(1.1, 0.9, 3.3, -0.85),
                ]
                let wood = BufferGeometryUtils.mergeGeometries([rootFlare, trunk] + limbs) ?? BufferGeometry()
                var parts = [
                    coloredPart(soil, 0, 0x5a4632), coloredPart(grate, 2, 0x2a2927),
                    coloredPart(wood, 0, 0x5a4632),
                ]
                for clump in clumps {
                    parts.append(coloredPart(clump, 1, 0x4c6a2b))
                }
                return BufferGeometryUtils.mergeGeometries(parts) ?? BufferGeometry()
            },
            createMaterial: {
                MeshStandardMaterial(
                    parameters: .init(vertexColors: true, color: 0xffffff, roughness: 0.85, metalness: 0)
                )
            },
            name: "StreetTrees",
        )
    }
}
