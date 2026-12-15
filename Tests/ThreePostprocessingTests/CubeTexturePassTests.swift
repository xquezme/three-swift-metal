import Testing
import ThreeObjects
import ThreePostprocessing
import ThreeTextures

@MainActor
@Suite("CubeTexturePass")
struct CubeTexturePassTests {
    @Test("Configures camera and cube texture")
    func configuresPass() {
        let camera = PerspectiveCamera()
        let texture = CubeTexture()
        let pass = CubeTexturePass(camera: camera, cubeTexture: texture, opacity: 0.5)
        #expect(pass.cubeTexture === texture)
        #expect(pass.material.envMap === texture)
        #expect(pass.material.transparent)
        pass.dispose()
    }
}
