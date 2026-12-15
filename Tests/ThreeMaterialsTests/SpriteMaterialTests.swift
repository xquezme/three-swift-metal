import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("SpriteMaterial")
struct SpriteMaterialTests {
    @Test("Extending")
    func extending() {
        let object = SpriteMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = SpriteMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = SpriteMaterial()
        #expect(object.type == "SpriteMaterial")
    }

    @Test("isSpriteMaterial")
    func isSpriteMaterial() {
        let object = SpriteMaterial()
        #expect(object.isSpriteMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = SpriteMaterial()
        expectBaseMaterialDefaults(material, transparent: true)
        #expect(material.color == Color(0xffffff))
        #expect(material.map == nil)
        #expect(material.alphaMap == nil)
        #expect(material.rotation == 0)
        #expect(material.sizeAttenuation == true)
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = SpriteMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                rotation: 1.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.rotation == 1.5)
        #expect(material.sizeAttenuation == false)
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = SpriteMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                rotation: 1.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        let material = SpriteMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "SpriteMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.rotation == 1.5)
        #expect(material.sizeAttenuation == false)
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = SpriteMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                rotation: 1.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "SpriteMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
