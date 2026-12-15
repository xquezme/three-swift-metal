import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("ShadowMaterial")
struct ShadowMaterialTests {
    @Test("Extending")
    func extending() {
        let object = ShadowMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ShadowMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = ShadowMaterial()
        #expect(object.type == "ShadowMaterial")
    }

    @Test("isShadowMaterial")
    func isShadowMaterial() {
        let object = ShadowMaterial()
        #expect(object.isShadowMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = ShadowMaterial()
        expectBaseMaterialDefaults(material, transparent: true)
        #expect(material.color == Color(0x000000))
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let material = ShadowMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x112233,
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x112233))
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let source = ShadowMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x112233,
                fog: false,
            )
        )
        let material = ShadowMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "ShadowMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x112233))
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let source = ShadowMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x112233,
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "ShadowMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
