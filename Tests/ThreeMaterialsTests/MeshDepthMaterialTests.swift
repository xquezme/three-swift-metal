import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshDepthMaterial")
struct MeshDepthMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshDepthMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshDepthMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshDepthMaterial()
        #expect(object.type == "MeshDepthMaterial")
    }

    @Test("isMeshDepthMaterial")
    func isMeshDepthMaterial() {
        let object = MeshDepthMaterial()
        #expect(object.isMeshDepthMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshDepthMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.depthPacking == BasicDepthPacking)
        #expect(material.map == nil)
        #expect(material.alphaMap == nil)
        #expect(material.displacementMap == nil)
        #expect(material.displacementScale == 1)
        #expect(material.displacementBias == 0)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshDepthMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                depthPacking: RGBADepthPacking,
                map: texture,
                displacementMap: texture,
                displacementScale: 2,
                displacementBias: 0.5,
                wireframe: true,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.depthPacking == RGBADepthPacking)
        #expect(material.map === texture)
        #expect(material.displacementMap === texture)
        #expect(material.displacementScale == 2)
        #expect(material.displacementBias == 0.5)
        #expect(material.wireframe)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshDepthMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                depthPacking: RGBADepthPacking,
                map: texture,
                displacementMap: texture,
                displacementScale: 2,
                displacementBias: 0.5,
                wireframe: true,
            )
        )
        let material = MeshDepthMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshDepthMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.depthPacking == RGBADepthPacking)
        #expect(material.map === texture)
        #expect(material.displacementMap === texture)
        #expect(material.displacementScale == 2)
        #expect(material.displacementBias == 0.5)
        #expect(material.wireframe)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshDepthMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                depthPacking: RGBADepthPacking,
                map: texture,
                displacementMap: texture,
                displacementScale: 2,
                displacementBias: 0.5,
                wireframe: true,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshDepthMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
