import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

let x: CGFloat = 2
let y: CGFloat = 3
let z: CGFloat = 4
let w: CGFloat = 5
let eps: CGFloat = 0.0001
let DegToRad: CGFloat = .pi / 180
let RadToDeg: CGFloat = 180 / .pi

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
}

func expectElementsClose(_ actual: [CGFloat], _ expected: [CGFloat], tolerance: CGFloat = 0.001) {
    #expect(actual.count == expected.count, "expected \(expected.count) elements, got \(actual.count)")
    for index in 0..<min(actual.count, expected.count) {
        expectClose(actual[index], expected[index], tolerance: tolerance)
    }
}

@MainActor
func attributeFlattenedValues(_ attribute: any GeometryAttribute) -> [CGFloat] {
    if let interleaved = attribute as? InterleavedBufferAttribute {
        var values: [CGFloat] = []
        let source = interleaved.data.array
        for index in 0..<interleaved.count {
            let start = index * interleaved.data.stride + interleaved.offset
            for component in 0..<interleaved.itemSize {
                values.append(source[start + component])
            }
        }
        return values
    }
    return attribute.array.toArray()
}

@MainActor
func bufferAttributeEquals(
    _ a: any GeometryAttribute,
    _ b: any GeometryAttribute,
    tolerance: CGFloat = 0.0001,
) -> Bool {
    guard a.count == b.count, a.itemSize == b.itemSize else { return false }
    let valuesA = attributeFlattenedValues(a)
    let valuesB = attributeFlattenedValues(b)
    let count = min(valuesA.count, valuesB.count)
    guard valuesA.count == valuesB.count else { return false }
    for index in 0..<count where abs(valuesA[index] - valuesB[index]) > tolerance {
        return false
    }
    return true
}

@MainActor
func getBBForVertices(_ vertices: [CGFloat]) -> Box3 {
    let geometry = BufferGeometry()
    geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
    geometry.computeBoundingBox()
    return geometry.boundingBox ?? Box3()
}

@MainActor
func getBSForVertices(_ vertices: [CGFloat]) -> Sphere {
    let geometry = BufferGeometry()
    geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
    geometry.computeBoundingSphere()
    return geometry.boundingSphere ?? Sphere()
}

@MainActor
func getNormalsForVertices(_ vertices: [CGFloat]) -> [CGFloat] {
    let geometry = BufferGeometry()
    geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
    geometry.computeVertexNormals()
    guard let normal = geometry.attributes["normal"] else {
        Issue.record("normal attribute was created")
        return []
    }
    return attributeFlattenedValues(normal)
}

func canonicalJSON(_ value: [String: Any]) -> String? {
    guard JSONSerialization.isValidJSONObject(value),
        let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
    else { return nil }
    return String(data: data, encoding: .utf8)
}

@MainActor
func runStandardGeometryTests(_ geometries: [BufferGeometry]) {
    for geometry in geometries {
        #expect(geometry.id >= 0)
        #expect(!geometry.uuid.isEmpty)

        let copy = geometry.clone()
        #expect(copy !== geometry)
        #expect(copy.uuid != geometry.uuid, "clone uuid should differ from original")
        #expect(copy.id != geometry.id, "clone id should differ from original")
        #expect(copy.type == geometry.type)
        #expect(copy.name == geometry.name)
        #expect(copy.parametersJSONMatches(geometry))
        #expect(copy.attributes.count == geometry.attributes.count)
        for (name, attribute) in geometry.attributes {
            guard let copied = copy.attributes[name] else {
                Issue.record("missing attribute \(name)")
                continue
            }
            #expect(bufferAttributeEquals(attribute, copied), "attribute \(name) differs after clone")
        }
        #expect(copy.groups == geometry.groups)
        #expect(copy.drawRange == geometry.drawRange)
        #expect(copy.boundingBox == geometry.boundingBox)
        #expect(copy.boundingSphere == geometry.boundingSphere)

        let json = geometry.toJSON()
        #expect((json["metadata"] as? [String: Any])?["version"] as? Double == 4.7)
        #expect((json["metadata"] as? [String: Any])?["type"] as? String == "BufferGeometry")
        #expect((json["metadata"] as? [String: Any])?["generator"] as? String == "BufferGeometry.toJSON")
        #expect(json["type"] as? String == geometry.type)
        #expect(json["uuid"] as? String == geometry.uuid)
        #expect(json["name"] as? String == geometry.name)
        #expect(json["id"] == nil)

        var originalWithoutUUID = json
        originalWithoutUUID.removeValue(forKey: "uuid")
        var cloneWithoutUUID = copy.toJSON()
        cloneWithoutUUID.removeValue(forKey: "uuid")
        #expect(canonicalJSON(originalWithoutUUID) == canonicalJSON(cloneWithoutUUID))
    }
}

@MainActor
extension BufferGeometry {
    func parametersJSONMatches(_ other: BufferGeometry) -> Bool {
        guard parameterValues != nil, other.parameterValues != nil else {
            return parameterValues == nil && other.parameterValues == nil
        }
        var lhs = toJSON()
        var rhs = other.toJSON()
        lhs.removeValue(forKey: "uuid")
        rhs.removeValue(forKey: "uuid")
        return canonicalJSON(lhs) == canonicalJSON(rhs)
    }
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
