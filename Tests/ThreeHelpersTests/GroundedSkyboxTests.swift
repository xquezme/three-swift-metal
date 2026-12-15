import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeTextures

@MainActor
@Suite("GroundedSkybox")
struct GroundedSkyboxTests {
    @Test("Builds a ground-projected sphere")
    func buildsSkybox() throws {
        let skybox = try GroundedSkybox(map: Texture(), height: 15, radius: 100, resolution: 8)
        #expect(skybox.type == "GroundedSkybox")
        #expect(skybox.geometry is SphereGeometry)
        #expect(skybox.material is MeshBasicMaterial)
    }

    @Test("Rejects non-positive dimensions")
    func rejectsInvalidDimensions() {
        #expect(throws: GroundedSkyboxError.self) {
            try GroundedSkybox(map: Texture(), height: 0, radius: 100)
        }
        #expect(throws: GroundedSkyboxError.self) {
            try GroundedSkybox(map: Texture(), height: 15, radius: -1)
        }
    }
}
