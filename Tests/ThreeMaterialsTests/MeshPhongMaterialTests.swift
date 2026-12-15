import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshPhongMaterial")
struct MeshPhongMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshPhongMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshPhongMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshPhongMaterial()
        #expect(object.type == "MeshPhongMaterial")
    }

    @Test("isMeshPhongMaterial")
    func isMeshPhongMaterial() {
        let object = MeshPhongMaterial()
        #expect(object.isMeshPhongMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshPhongMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.specular == Color(0x111111))
        #expect(material.shininess == 30)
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
        #expect(material.specularMap == nil)
        #expect(material.alphaMap == nil)
        #expect(material.envMap == nil)
        #expect(material.envMapRotation == Euler())
        #expect(material.combine == MultiplyOperation)
        #expect(material.reflectivity == 1)
        #expect(material.envMapIntensity == 1)
        #expect(material.refractionRatio == 0.98)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.wireframeLinecap == "round")
        #expect(material.wireframeLinejoin == "round")
        #expect(material.flatShading == false)
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshPhongMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                specular: 0x222222,
                shininess: 100,
                map: texture,
                flatShading: true,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.specular == Color(0x222222))
        #expect(material.shininess == 100)
        #expect(material.flatShading)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshPhongMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                specular: 0x222222,
                shininess: 100,
                map: texture,
                flatShading: true,
            )
        )
        let material = MeshPhongMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshPhongMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.specular == Color(0x222222))
        #expect(material.shininess == 100)
        #expect(material.flatShading)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshPhongMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                specular: 0x222222,
                shininess: 100,
                map: texture,
                flatShading: true,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshPhongMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
