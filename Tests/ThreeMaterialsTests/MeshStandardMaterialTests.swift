import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshStandardMaterial")
struct MeshStandardMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshStandardMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshStandardMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshStandardMaterial()
        #expect(object.type == "MeshStandardMaterial")
    }

    @Test("isMeshStandardMaterial")
    func isMeshStandardMaterial() {
        let object = MeshStandardMaterial()
        #expect(object.isMeshStandardMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshStandardMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.roughness == 1)
        #expect(material.metalness == 0)
        #expect(material.map == nil)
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
        #expect(material.roughnessMap == nil)
        #expect(material.metalnessMap == nil)
        #expect(material.alphaMap == nil)
        #expect(material.envMap == nil)
        #expect(material.envMapRotation == Euler())
        #expect(material.envMapIntensity == 1)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.wireframeLinecap == "round")
        #expect(material.wireframeLinejoin == "round")
        #expect(material.flatShading == false)
        #expect(material.fog == true)
        #expect(material.defines == ["STANDARD": ""])
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshStandardMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                metalness: 0.6,
                map: texture,
                emissive: 0x0000ff,
                normalScale: Vector2(2, 2),
                envMapIntensity: 2,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.roughness == 0.4)
        #expect(material.metalness == 0.6)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.normalScale == Vector2(2, 2))
        #expect(material.envMapIntensity == 2)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshStandardMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                metalness: 0.6,
                map: texture,
                emissive: 0x0000ff,
                normalScale: Vector2(2, 2),
                envMapIntensity: 2,
            )
        )
        let material = MeshStandardMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshStandardMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.roughness == 0.4)
        #expect(material.metalness == 0.6)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.normalScale == Vector2(2, 2))
        #expect(material.envMapIntensity == 2)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshStandardMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                metalness: 0.6,
                map: texture,
                emissive: 0x0000ff,
                normalScale: Vector2(2, 2),
                envMapIntensity: 2,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshStandardMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
