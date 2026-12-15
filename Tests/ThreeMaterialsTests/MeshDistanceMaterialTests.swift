import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshDistanceMaterial")
struct MeshDistanceMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshDistanceMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshDistanceMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshDistanceMaterial()
        #expect(object.type == "MeshDistanceMaterial")
    }

    @Test("isMeshDistanceMaterial")
    func isMeshDistanceMaterial() {
        let object = MeshDistanceMaterial()
        #expect(object.isMeshDistanceMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshDistanceMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.map == nil)
        #expect(material.alphaMap == nil)
        #expect(material.displacementMap == nil)
        #expect(material.displacementScale == 1)
        #expect(material.displacementBias == 0)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshDistanceMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                map: texture,
                displacementMap: texture,
                displacementScale: 2.5,
                displacementBias: -1,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.map === texture)
        #expect(material.displacementMap === texture)
        #expect(material.displacementScale == 2.5)
        #expect(material.displacementBias == -1)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshDistanceMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                map: texture,
                displacementMap: texture,
                displacementScale: 2.5,
                displacementBias: -1,
            )
        )
        let material = MeshDistanceMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshDistanceMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.map === texture)
        #expect(material.displacementMap === texture)
        #expect(material.displacementScale == 2.5)
        #expect(material.displacementBias == -1)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshDistanceMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                map: texture,
                displacementMap: texture,
                displacementScale: 2.5,
                displacementBias: -1,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshDistanceMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
