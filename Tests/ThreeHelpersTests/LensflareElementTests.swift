import Testing
import ThreeHelpers
import ThreeMath
import ThreeTextures

@MainActor
@Suite("LensflareElement")
struct LensflareElementTests {
    @Test("Stores texture, size, distance, and color")
    func elementProperties() {
        let texture = Texture()
        let element = LensflareElement(texture: texture, size: 512, distance: 0.6)
        #expect(element.texture === texture)
        #expect(element.size == 512)
        #expect(element.distance == 0.6)
        #expect(element.color.getHex() == 0xffffff)
        element.color.setHex(0xff0000)
        #expect(element.color.getHex() == 0xff0000)
        element.size = 128
        #expect(element.size == 128)
    }
}
