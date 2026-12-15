import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Vector3, _ expected: Vector3, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
}

func expectClose(_ actual: Quaternion, _ expected: Quaternion, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
    expectClose(actual.z, expected.z, tolerance: tolerance)
    expectClose(actual.w, expected.w, tolerance: tolerance)
}

func expectColorClose(_ actual: Color, _ expected: Color, tolerance: CGFloat = 1e-5) {
    expectClose(actual.r, expected.r, tolerance: tolerance)
    expectClose(actual.g, expected.g, tolerance: tolerance)
    expectClose(actual.b, expected.b, tolerance: tolerance)
}

@MainActor
func attributeValues(_ attribute: (any GeometryAttribute)?) -> [CGFloat] {
    attribute?.array.toArray() ?? []
}

@MainActor
func geometryAttributeValues(_ geometry: BufferGeometry, _ name: String) -> [CGFloat] {
    attributeValues(geometry.attributes[name])
}

@MainActor
func expectAttributeClose(
    _ actual: [CGFloat],
    _ expected: [CGFloat],
    tolerance: CGFloat = 1e-4,
) {
    #expect(actual.count == expected.count, "expected \(expected.count) values, got \(actual.count)")
    for index in 0..<min(actual.count, expected.count) {
        expectClose(actual[index], expected[index], tolerance: tolerance)
    }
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
        #expect(copy.attributes.count == geometry.attributes.count)
        for (name, attribute) in geometry.attributes {
            guard let copied = copy.attributes[name] else {
                Issue.record("missing attribute \(name)")
                continue
            }
            #expect(copied.count == attribute.count)
            #expect(copied.itemSize == attribute.itemSize)
            #expect(attributeValues(copied) == attributeValues(attribute))
        }
        #expect(copy.groups == geometry.groups)
        #expect(copy.drawRange == geometry.drawRange)
        #expect(copy.boundingBox == geometry.boundingBox)
        #expect(copy.boundingSphere == geometry.boundingSphere)

        let json = geometry.toJSON()
        #expect((json["metadata"] as? [String: Any])?["version"] as? Double == 4.7)
        #expect(json["type"] as? String == geometry.type)
        #expect(json["uuid"] as? String == geometry.uuid)
        #expect(json["name"] as? String == geometry.name)

        var originalWithoutUUID = json
        originalWithoutUUID.removeValue(forKey: "uuid")
        var cloneWithoutUUID = copy.toJSON()
        cloneWithoutUUID.removeValue(forKey: "uuid")
        #expect(canonicalJSON(originalWithoutUUID) == canonicalJSON(cloneWithoutUUID))
    }
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
