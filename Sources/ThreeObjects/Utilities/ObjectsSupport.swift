import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath

@MainActor
func readableGeometryAttribute(
    _ geometry: BufferGeometry,
    _ name: String,
) -> (any BufferAttributeReadable)? {
    geometry.attributes[name] as? any BufferAttributeReadable
}

func addingObjectJSONMetadata(_ data: [String: Any]) -> [String: Any] {
    var result = data
    result["metadata"] =
        [
            "version": 4.7,
            "type": "Object",
            "generator": "Object3D.toJSON",
        ] as [String: Any]
    return result
}
