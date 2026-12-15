import Testing
import ThreeCore
import ThreeHelpers
import ThreeTextures

@MainActor
@Suite("LensflareMesh")
struct LensflareMeshTests {
    @Test("Creates lens flare mesh with elements")
    func flare() {
        let flare = LensflareMesh()
        #expect(flare.isLensflareMesh)
        #expect(flare.isLensflare)
        #expect(flare.type == "LensflareMesh")
        let element = LensflareElement(texture: Texture(), size: 128, distance: 0)
        flare.addElement(element)
        #expect(flare.elements.count == 1)
        #expect(flare.children.count == 1)
        flare.dispose()
    }
}
