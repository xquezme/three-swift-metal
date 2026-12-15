import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshNormalMaterial")
struct MeshNormalMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshNormalMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshNormalMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshNormalMaterial()
        #expect(object.type == "MeshNormalMaterial")
    }

    @Test("isMeshNormalMaterial")
    func isMeshNormalMaterial() {
        let object = MeshNormalMaterial()
        #expect(object.isMeshNormalMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshNormalMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.bumpMap == nil)
        #expect(material.bumpScale == 1)
        #expect(material.normalMap == nil)
        #expect(material.normalMapType == TangentSpaceNormalMap)
        #expect(material.normalScale == Vector2(1, 1))
        #expect(material.displacementMap == nil)
        #expect(material.displacementScale == 1)
        #expect(material.displacementBias == 0)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.flatShading == false)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshNormalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                bumpScale: 2,
                normalMap: texture,
                normalScale: Vector2(2, 3),
                displacementBias: 0.5,
                flatShading: true,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.normalMap === texture)
        #expect(material.bumpScale == 2)
        #expect(material.normalScale == Vector2(2, 3))
        #expect(material.displacementBias == 0.5)
        #expect(material.flatShading)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshNormalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                bumpScale: 2,
                normalMap: texture,
                normalScale: Vector2(2, 3),
                displacementBias: 0.5,
                flatShading: true,
            )
        )
        let material = MeshNormalMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshNormalMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.normalMap === texture)
        #expect(material.bumpScale == 2)
        #expect(material.normalScale == Vector2(2, 3))
        #expect(material.displacementBias == 0.5)
        #expect(material.flatShading)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshNormalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                bumpScale: 2,
                normalMap: texture,
                normalScale: Vector2(2, 3),
                displacementBias: 0.5,
                flatShading: true,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshNormalMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
