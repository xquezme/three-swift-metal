import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshMatcapMaterial")
struct MeshMatcapMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshMatcapMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshMatcapMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshMatcapMaterial()
        #expect(object.type == "MeshMatcapMaterial")
    }

    @Test("defines")
    func defines() {
        let actual = MeshMatcapMaterial().defines
        #expect(actual == ["MATCAP": ""])
    }

    @Test("isMeshMatcapMaterial")
    func isMeshMatcapMaterial() {
        let object = MeshMatcapMaterial()
        #expect(object.isMeshMatcapMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshMatcapMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.matcap == nil)
        #expect(material.map == nil)
        #expect(material.bumpMap == nil)
        #expect(material.bumpScale == 1)
        #expect(material.normalMap == nil)
        #expect(material.normalMapType == TangentSpaceNormalMap)
        #expect(material.normalScale == Vector2(1, 1))
        #expect(material.displacementMap == nil)
        #expect(material.displacementScale == 1)
        #expect(material.displacementBias == 0)
        #expect(material.alphaMap == nil)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.flatShading == false)
        #expect(material.fog == true)
        #expect(material.defines == ["MATCAP": ""])
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshMatcapMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                matcap: texture,
                bumpScale: 2,
                flatShading: true,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.matcap === texture)
        #expect(material.bumpScale == 2)
        #expect(material.flatShading)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshMatcapMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                matcap: texture,
                bumpScale: 2,
                flatShading: true,
            )
        )
        let material = MeshMatcapMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshMatcapMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.matcap === texture)
        #expect(material.bumpScale == 2)
        #expect(material.flatShading)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshMatcapMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                matcap: texture,
                bumpScale: 2,
                flatShading: true,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshMatcapMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
