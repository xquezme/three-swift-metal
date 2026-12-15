import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath

@MainActor
@Suite("LDrawConditionalLineMaterial")
struct LDrawConditionalLineMaterialTests {
    @Test("Provides conditional line uniforms and shader sources")
    func material() {
        let material = LDrawConditionalLineMaterial()
        #expect(material.type == "LDrawConditionalLineMaterial")
        #expect(material.isLDrawConditionalLineMaterial)
        #expect(material.color.getHex() == 0xffffff)
        #expect(material.opacity == 1)
        #expect(material.vertexShader.contains("control0"))
        #expect(material.vertexShader.contains("control1"))
        #expect(material.vertexShader.contains("direction"))
        #expect(material.fragmentShader.contains("discardFlag"))
        #expect(material.fragmentShader.contains("diffuse"))
        material.color = Color(0xff0000)
        material.opacity = 0.25
        #expect(material.color.getHex() == 0xff0000)
        #expect(material.opacity == 0.25)
        let custom = LDrawConditionalLineMaterial(color: Color(0x00ff00), opacity: 0.5)
        #expect(custom.color.getHex() == 0x00ff00)
        #expect(custom.opacity == 0.5)
    }
}
