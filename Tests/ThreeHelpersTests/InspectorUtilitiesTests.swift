import Foundation
import Testing
import ThreeHelpers

@MainActor
@Suite("InspectorUtilities")
struct InspectorUtilitiesTests {
    @Test("Stores and removes inspector items and formats labels")
    func utilities() {
        let id = "inspector-utilities-test"
        setItem(id, ["tab": "viewer", "count": 3])
        #expect(getItem(id)["tab"] as? String == "viewer")
        setItem(id, nil)
        #expect(getItem(id).isEmpty)
        #expect(formatBytes(0) == "0 Bytes")
        #expect(formatBytes(1024) == "1.0 KB")
        #expect(splitCamelCase("cameraPosition") == "camera Position")
        #expect(splitCamelCase("Mesh2Basic") == "Mesh2 Basic")
        let span = createValueSpan()
        setText(span, "value")
        #expect(getText(span) == "value")
        let split = splitPath(" /materials /brass.mtlx ")
        #expect(split.path == "/materials")
        #expect(split.name == "brass.mtlx")
        let nested = splitPath("/materials/brass.mtlx")
        #expect(nested.path == "/materials")
        #expect(nested.name == "brass.mtlx")
    }
}
