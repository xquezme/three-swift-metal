import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("LineBasicMaterial")
struct LineBasicMaterialTests {
    @Test("Extending")
    func extending() {
        let object = LineBasicMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineBasicMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = LineBasicMaterial()
        #expect(object.type == "LineBasicMaterial")
    }

    @Test("isLineBasicMaterial")
    func isLineBasicMaterial() {
        let object = LineBasicMaterial()
        #expect(object.isLineBasicMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = LineBasicMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.map == nil)
        #expect(material.linewidth == 1)
        #expect(material.linecap == "round")
        #expect(material.linejoin == "round")
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = LineBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                linecap: "bevel",
                linejoin: "miter",
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.linewidth == 2)
        #expect(material.linecap == "bevel")
        #expect(material.linejoin == "miter")
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = LineBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                linecap: "bevel",
                linejoin: "miter",
                fog: false,
            )
        )
        let material = LineBasicMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "LineBasicMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.linewidth == 2)
        #expect(material.linecap == "bevel")
        #expect(material.linejoin == "miter")
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = LineBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                linecap: "bevel",
                linejoin: "miter",
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "LineBasicMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
