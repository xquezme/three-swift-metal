import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeObjects

@MainActor
@Suite("USDComposer")
struct USDComposerTests {
    @Test("Composes primitive geometry from parsed USD specs")
    func composeMesh() throws {
        let text = """
            #usda 1.0
            (
                defaultPrim = "World"
                metersPerUnit = 1
                upAxis = "Y"
            )
            def Xform "World"
            {
                def Mesh "Quad"
                {
                    int[] faceVertexCounts = [4]
                    int[] faceVertexIndices = [0, 1, 2, 3]
                    point3f[] points = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (0, 1, 0)]
                }
            }
            """
        let parsed = USDAParser().parseData(text)
        let composer = USDComposer()
        let group = composer.compose(parsed)
        #expect(group.children.count >= 1)
        #expect(composer._getAttributes("/World/Quad").isEmpty == false)
        #expect(group.userData["skeleton"] == nil)
    }
}
