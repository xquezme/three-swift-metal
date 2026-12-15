import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath
import ThreeObjects

@MainActor
@Suite("VRMLLoader")
struct VRMLLoaderTests {
    @Test("Parses VRML coordinate and index blocks")
    func vrml() throws {
        let text = """
            #VRML V2.0 utf8
            Shape {
                geometry IndexedFaceSet {
                    coord Coordinate {
                        point [ 0 0 0, 1 0 0, 1 1 0, 0 1 0 ]
                    }
                    coordIndex [ 0 1 2 -1 0 2 3 -1 ]
                }
            }
            """
        let group = try VRMLLoader().parse(text)
        #expect(group.name == "VRML")
        #expect(group.children.count == 1)
        let mesh = group.children.first as? Mesh
        #expect(mesh?.name == "Shape")
        #expect(mesh?.geometry.attributes["position"]?.count == 4)
        #expect(mesh?.geometry.attributes["normal"] != nil)
        #expect(mesh?.geometry.boundingSphere != nil)
        let index = mesh?.geometry.index as? BufferAttribute
        #expect(index?.count == 6)
        #expect(try VRMLLoader().parse(Data(text.utf8)).children.count == 1)
        #expect(throws: VRMLLoaderError.self) {
            try VRMLLoader().parse(Data("invalid".utf8))
        }
    }
}
