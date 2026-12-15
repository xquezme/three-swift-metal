import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers

@MainActor
@Suite("Modifiers")
struct ModifiersTests {
    @Test("Tessellates long edges")
    func tessellates() {
        let modifier = TessellateModifier()
        #expect(modifier.maxEdgeLength == 0.1)
        #expect(modifier.maxIterations == 6)
        let plane = PlaneGeometry(1, 1, 1, 1)
        let tessellated = TessellateModifier(maxEdgeLength: 0.75, maxIterations: 2).modify(plane)
        #expect(tessellated.index == nil)
        #expect(tessellated.attributes["position"]?.count == 24)
        #expect(tessellated.attributes["normal"]?.count == 24)
        #expect(tessellated.attributes["uv"]?.count == 24)
        let unchanged = TessellateModifier(maxEdgeLength: 10, maxIterations: 1).modify(plane)
        #expect(unchanged.attributes["position"]?.count == 6)
    }

    @Test("Splits edges above the cutoff angle")
    func splitsEdges() {
        let box = BoxGeometry(1, 1, 1)
        let split = EdgeSplitModifier().modify(box, CGFloat.pi * 0.25)
        #expect(split.index?.count == 36)
        #expect(split.attributes["position"]?.count == 36)
        #expect(split.attributes["normal"]?.count == 36)
        let noNormals = EdgeSplitModifier().modify(box, CGFloat.pi * 0.25, tryKeepNormals: false)
        #expect(noNormals.index?.count == 36)
        #expect(noNormals.attributes["normal"]?.count == 36)
        let plane = PlaneGeometry(1, 1, 1, 1)
        let planar = EdgeSplitModifier().modify(plane, CGFloat.pi * 0.25)
        #expect(planar.index?.count == 6)
        #expect(planar.attributes["position"]?.count == 6)
        let nonIndexed = BoxGeometry(1, 1, 1).toNonIndexed()
        let indexed = EdgeSplitModifier().modify(nonIndexed, CGFloat.pi * 0.25)
        #expect(indexed.index != nil)
        #expect(indexed.index?.count == 36)
    }
}
