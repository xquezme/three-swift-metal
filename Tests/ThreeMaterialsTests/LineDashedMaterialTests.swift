import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("LineDashedMaterial")
struct LineDashedMaterialTests {
    @Test("Extending")
    func extending() {
        let object = LineDashedMaterial()
        let base: LineBasicMaterial = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = LineDashedMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = LineDashedMaterial()
        #expect(object.type == "LineDashedMaterial")
    }

    @Test("isLineDashedMaterial")
    func isLineDashedMaterial() {
        let object = LineDashedMaterial()
        #expect(object.isLineDashedMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = LineDashedMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.scale == 1)
        #expect(material.dashSize == 3)
        #expect(material.gapSize == 1)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = LineDashedMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                fog: false,
                scale: 2,
                dashSize: 5,
                gapSize: 2,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.linewidth == 2)
        #expect(material.scale == 2)
        #expect(material.dashSize == 5)
        #expect(material.gapSize == 2)
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = LineDashedMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                fog: false,
                scale: 2,
                dashSize: 5,
                gapSize: 2,
            )
        )
        let material = LineDashedMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "LineDashedMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.linewidth == 2)
        #expect(material.scale == 2)
        #expect(material.dashSize == 5)
        #expect(material.gapSize == 2)
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = LineDashedMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                linewidth: 2,
                fog: false,
                scale: 2,
                dashSize: 5,
                gapSize: 2,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "LineDashedMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
