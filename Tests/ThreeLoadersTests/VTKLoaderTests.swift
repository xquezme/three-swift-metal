import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

@MainActor
@Suite("VTKLoader")
struct VTKLoaderTests {
    @Test("Parses ASCII points and polygons")
    func vtk() throws {
        let text = """
            # vtk DataFile Version 3.0
            example
            ASCII
            DATASET POLYDATA
            POINTS 4 float
            0 0 0
            1 0 0
            1 1 0
            0 1 0
            POLYGONS 2 2
            3 0 1 2
            4 0 1 2 3
            """
        let geometry = try VTKLoader().parse(Data(text.utf8))
        #expect(geometry.attributes["position"]?.count == 4)
        #expect(geometry.attributes["normal"] != nil)
        #expect(geometry.index?.count == 9)
        #expect(geometry.boundingBox?.max.x == 1)
        #expect(geometry.boundingBox?.max.y == 1)
        #expect(geometry.boundingSphere?.radius ?? 0 > 0)
        #expect(try VTKLoader().parse(text).index?.count == 9)
        #expect(throws: VTKLoaderError.self) {
            try VTKLoader().parse(Data("bad".utf8))
        }
        let binary = "# vtk DataFile Version 3.0\nexample\nBINARY\nDATASET POLYDATA\nPOINTS 1 float\n"
        #expect(throws: VTKLoaderError.self) {
            try VTKLoader().parse(Data(binary.utf8))
        }
    }
}
