import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("PointsMaterial")
struct PointsMaterialTests {
    @Test("Extending")
    func extending() {
        let object = PointsMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PointsMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = PointsMaterial()
        #expect(object.type == "PointsMaterial")
    }

    @Test("isPointsMaterial")
    func isPointsMaterial() {
        let object = PointsMaterial()
        #expect(object.isPointsMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = PointsMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.map == nil)
        #expect(material.alphaMap == nil)
        #expect(material.size == 1)
        #expect(material.sizeAttenuation == true)
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = PointsMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                size: 0.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.size == 0.5)
        #expect(material.sizeAttenuation == false)
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = PointsMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                size: 0.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        let material = PointsMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "PointsMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.size == 0.5)
        #expect(material.sizeAttenuation == false)
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = PointsMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                size: 0.5,
                sizeAttenuation: false,
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "PointsMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
