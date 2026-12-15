import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshToonMaterial")
struct MeshToonMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshToonMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshToonMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshToonMaterial()
        #expect(object.type == "MeshToonMaterial")
    }

    @Test("isMeshToonMaterial")
    func isMeshToonMaterial() {
        let object = MeshToonMaterial()
        #expect(object.isMeshToonMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshToonMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.map == nil)
        #expect(material.gradientMap == nil)
        #expect(material.lightMap == nil)
        #expect(material.lightMapIntensity == 1)
        #expect(material.aoMap == nil)
        #expect(material.aoMapIntensity == 1)
        #expect(material.emissive == Color(0x000000))
        #expect(material.emissiveIntensity == 1)
        #expect(material.emissiveMap == nil)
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
        #expect(material.wireframeLinecap == "round")
        #expect(material.wireframeLinejoin == "round")
        #expect(material.fog == true)
        #expect(material.defines == ["TOON": ""])
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshToonMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                gradientMap: texture,
                emissive: 0x0000ff,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.gradientMap === texture)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.wireframeLinecap == "bevel")
        #expect(material.fog == false)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshToonMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                gradientMap: texture,
                emissive: 0x0000ff,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        let material = MeshToonMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshToonMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.gradientMap === texture)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.wireframeLinecap == "bevel")
        #expect(material.fog == false)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshToonMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                gradientMap: texture,
                emissive: 0x0000ff,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshToonMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
