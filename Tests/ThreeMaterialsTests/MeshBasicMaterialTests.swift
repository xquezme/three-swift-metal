import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshBasicMaterial")
struct MeshBasicMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshBasicMaterial()
        let base: Material = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshBasicMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshBasicMaterial()
        #expect(object.type == "MeshBasicMaterial")
    }

    @Test("isMeshBasicMaterial")
    func isMeshBasicMaterial() {
        let object = MeshBasicMaterial()
        #expect(object.isMeshBasicMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshBasicMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.color == Color(0xffffff))
        #expect(material.map == nil)
        #expect(material.lightMap == nil)
        #expect(material.lightMapIntensity == 1)
        #expect(material.aoMap == nil)
        #expect(material.aoMapIntensity == 1)
        #expect(material.specularMap == nil)
        #expect(material.alphaMap == nil)
        #expect(material.envMap == nil)
        #expect(material.envMapRotation == Euler())
        #expect(material.combine == MultiplyOperation)
        #expect(material.reflectivity == 1)
        #expect(material.refractionRatio == 0.98)
        #expect(material.wireframe == false)
        #expect(material.wireframeLinewidth == 1)
        #expect(material.wireframeLinecap == "round")
        #expect(material.wireframeLinejoin == "round")
        #expect(material.fog == true)
        #expect(material.defines.isEmpty)
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                envMapRotation: Euler(1, 2, 3),
                combine: AddOperation,
                reflectivity: 0.25,
                wireframe: true,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.wireframe)
        #expect(material.fog == false)
        #expect(material.envMapRotation == Euler(1, 2, 3))
        #expect(material.combine == AddOperation)
        #expect(material.reflectivity == 0.25)
        #expect(material.wireframeLinecap == "bevel")
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                envMapRotation: Euler(1, 2, 3),
                combine: AddOperation,
                reflectivity: 0.25,
                wireframe: true,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        let material = MeshBasicMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshBasicMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.wireframe)
        #expect(material.fog == false)
        #expect(material.envMapRotation == Euler(1, 2, 3))
        #expect(material.combine == AddOperation)
        #expect(material.reflectivity == 0.25)
        #expect(material.wireframeLinecap == "bevel")
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshBasicMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                map: texture,
                envMapRotation: Euler(1, 2, 3),
                combine: AddOperation,
                reflectivity: 0.25,
                wireframe: true,
                wireframeLinecap: "bevel",
                fog: false,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshBasicMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }
}
