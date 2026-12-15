import Testing
import ThreeLoaders
import ThreeTextures

@MainActor
@Suite("VOX types")
struct VOXTypeTests {
    @Test("VOX mesh and 3D texture wrappers")
    func voxTypes() {
        let chunk = VOXChunk(data: [0, 0, 0, 1])
        let mesh = VOXMesh(chunk: chunk)
        #expect(mesh.type == "VOXMesh")
        #expect(mesh.geometry.attributes["position"] != nil)
        let texture = VOXData3DTexture(chunk: chunk)
        #expect(texture.image != nil)
        let emptyMesh = VOXMesh()
        #expect(emptyMesh.type == "VOXMesh")
    }
}
