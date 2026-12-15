import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshLambertMaterial")
struct MeshLambertMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshLambertMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshLambertMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshLambertMaterial()
        #expect(object.type == "MeshLambertMaterial")
    }

    @Test("isMeshLambertMaterial")
    func isMeshLambertMaterial() {
        let object = MeshLambertMaterial()
        #expect(object.isMeshLambertMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshLambertMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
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
        let material = MeshLambertMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                emissive: 0x0000ff,
                emissiveIntensity: 2,
                normalMapType: ObjectSpaceNormalMap,
                envMapIntensity: 0.5,
                flatShading: true,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.emissiveIntensity == 2)
        #expect(material.normalMapType == ObjectSpaceNormalMap)
        #expect(material.flatShading)
        #expect(material.envMapIntensity == 0.5)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshLambertMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                emissive: 0x0000ff,
                emissiveIntensity: 2,
                normalMapType: ObjectSpaceNormalMap,
                envMapIntensity: 0.5,
                flatShading: true,
            )
        )
        let material = MeshLambertMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshLambertMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.emissive == Color(0x0000ff))
        #expect(material.emissiveIntensity == 2)
        #expect(material.normalMapType == ObjectSpaceNormalMap)
        #expect(material.flatShading)
        #expect(material.envMapIntensity == 0.5)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshLambertMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                emissive: 0x0000ff,
                emissiveIntensity: 2,
                normalMapType: ObjectSpaceNormalMap,
                envMapIntensity: 0.5,
                flatShading: true,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshLambertMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
