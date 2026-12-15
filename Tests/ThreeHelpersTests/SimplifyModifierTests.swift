import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("SimplifyModifier")
struct SimplifyModifierTests {
    @Test("Simplifies geometry and preserves attributes")
    func simplify() async throws {
        let source = BoxGeometry(1, 1, 1)
        let originalPositions = source.attributes["position"]?.count ?? 0
        let originalIndex = (source.index as? BufferAttribute)?.count ?? 0
        let modifier = SimplifyModifier()
        let result = try await modifier.modify(source, 6)
        let positions = result.attributes["position"]?.count ?? 0
        let indexCount = (result.index as? BufferAttribute)?.count ?? 0
        #expect(positions < originalPositions)
        #expect(positions >= 3)
        #expect(indexCount < originalIndex)
        #expect(indexCount % 3 == 0)
        #expect(result.attributes["normal"] != nil)
        #expect(result.attributes["uv"] != nil)
        #expect(result.boundingBox != nil)
        #expect(result.boundingSphere != nil)
        let same = try await modifier.modify(source, 0)
        #expect(same !== source)
        #expect(same.attributes["position"]?.count == originalPositions)
        await #expect(throws: SimplifyModifierError.self) {
            _ = try await modifier.modify(source, -1)
        }
        await #expect(throws: SimplifyModifierError.self) {
            _ = try await modifier.modify(BufferGeometry(), 1)
        }
    }
}
