import CoreGraphics
import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

@MainActor
@Suite("MeshPhysicalMaterial")
struct MeshPhysicalMaterialTests {
    @Test("Extending")
    func extending() {
        let object = MeshPhysicalMaterial()
        let base: MeshStandardMaterial = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = MeshPhysicalMaterial()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = MeshPhysicalMaterial()
        #expect(object.type == "MeshPhysicalMaterial")
    }

    @Test("isMeshPhysicalMaterial")
    func isMeshPhysicalMaterial() {
        let object = MeshPhysicalMaterial()
        #expect(object.isMeshPhysicalMaterial)
    }

    @Test("defaults")
    func defaults() {
        let material = MeshPhysicalMaterial()
        expectBaseMaterialDefaults(material)
        #expect(material.anisotropy == 0)
        #expect(material.anisotropyRotation == 0)
        #expect(material.anisotropyMap == nil)
        #expect(material.clearcoat == 0)
        #expect(material.clearcoatMap == nil)
        #expect(material.clearcoatRoughness == 0)
        #expect(material.clearcoatRoughnessMap == nil)
        #expect(material.clearcoatNormalScale == Vector2(1, 1))
        #expect(material.clearcoatNormalMap == nil)
        #expect(material.diffuseRoughness == 0)
        #expect(material.diffuseRoughnessMap == nil)
        #expect(material.dispersion == 0)
        #expect(material.ior == 1.5)
        expectClose(material.reflectivity, 0.5)
        #expect(material.iridescence == 0)
        #expect(material.iridescenceMap == nil)
        #expect(material.iridescenceIOR == 1.3)
        #expect(material.iridescenceThicknessMinimum == 100)
        #expect(material.iridescenceThicknessMaximum == 400)
        #expect(material.iridescenceThicknessMap == nil)
        #expect(material.iridescenceThicknessRange == [100, 400])
        #expect(material.retroreflectivity == 0)
        #expect(material.sheen == 0)
        #expect(material.sheenColor == Color(0x000000))
        #expect(material.sheenColorMap == nil)
        #expect(material.sheenRoughness == 1)
        #expect(material.sheenRoughnessMap == nil)
        #expect(material.transmission == 0)
        #expect(material.transmissionMap == nil)
        #expect(material.thickness == 0)
        #expect(material.thicknessMap == nil)
        #expect(material.attenuationDistance == .infinity)
        #expect(material.attenuationColor == Color(1, 1, 1))
        #expect(material.specularIntensity == 1)
        #expect(material.specularIntensityMap == nil)
        #expect(material.specularColor == Color(1, 1, 1))
        #expect(material.specularColorMap == nil)
        #expect(material.defines == ["STANDARD": "", "PHYSICAL": ""])
    }

    @Test("parameters")
    func parameters() {
        let texture = Texture()
        let material = MeshPhysicalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                map: texture,
                anisotropy: 0.5,
                clearcoat: 0.8,
                clearcoatNormalMap: texture,
                ior: 1.4,
                retroreflectivity: 0.25,
                sheen: 0.3,
                transmission: 0.5,
                thickness: 2,
                attenuationColor: 0xff0000,
                specularColor: 0x00ffff,
            )
        )
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.roughness == 0.4)
        #expect(material.clearcoat == 0.8)
        #expect(material.ior == 1.4)
        expectClose(material.reflectivity, 2.5 * 0.4 / 2.4)
        #expect(material.transmission == 0.5)
        #expect(material.sheen == 0.3)
        #expect(material.retroreflectivity == 0.25)
        #expect(material.anisotropy == 0.5)
        #expect(material.specularColor == Color(0x00ffff))
        #expect(material.attenuationColor == Color(0xff0000))
        #expect(material.thickness == 2)
        #expect(material.clearcoatNormalMap === texture)
    }

    @Test("copy")
    func copy() {
        let texture = Texture()
        let source = MeshPhysicalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                map: texture,
                anisotropy: 0.5,
                clearcoat: 0.8,
                clearcoatNormalMap: texture,
                ior: 1.4,
                retroreflectivity: 0.25,
                sheen: 0.3,
                transmission: 0.5,
                thickness: 2,
                attenuationColor: 0xff0000,
                specularColor: 0x00ffff,
            )
        )
        let material = MeshPhysicalMaterial()
        material.copy(source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshPhysicalMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.side == DoubleSide)
        #expect(material.color == Color(0x00ff00))
        #expect(material.map === texture)
        #expect(material.roughness == 0.4)
        #expect(material.clearcoat == 0.8)
        #expect(material.ior == 1.4)
        expectClose(material.reflectivity, 2.5 * 0.4 / 2.4)
        #expect(material.transmission == 0.5)
        #expect(material.sheen == 0.3)
        #expect(material.retroreflectivity == 0.25)
        #expect(material.anisotropy == 0.5)
        #expect(material.specularColor == Color(0x00ffff))
        #expect(material.attenuationColor == Color(0xff0000))
        #expect(material.thickness == 2)
        #expect(material.clearcoatNormalMap === texture)
    }

    @Test("clone")
    func clone() {
        let texture = Texture()
        let source = MeshPhysicalMaterial(
            parameters: .init(
                side: DoubleSide,
                opacity: 0.5,
                transparent: true,
                color: 0x00ff00,
                roughness: 0.4,
                map: texture,
                anisotropy: 0.5,
                clearcoat: 0.8,
                clearcoatNormalMap: texture,
                ior: 1.4,
                retroreflectivity: 0.25,
                sheen: 0.3,
                transmission: 0.5,
                thickness: 2,
                attenuationColor: 0xff0000,
                specularColor: 0x00ffff,
            )
        )
        let material = source.clone()
        #expect(material !== source)
        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "MeshPhysicalMaterial")
        #expect(material.opacity == 0.5)
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.5)
    }

    @Test("retroreflectivity")
    func retroreflectivity() {
        let object = MeshPhysicalMaterial()
        #expect(object.retroreflectivity == 0)
        object.retroreflectivity = 0.75
        #expect(object.retroreflectivity == 0.75)
    }

    @Test("copy copies retroreflectivity")
    func copyCopiesRetroreflectivity() {
        let source = MeshPhysicalMaterial(parameters: .init(retroreflectivity: 0.5))
        let object = MeshPhysicalMaterial()
        object.copy(source)
        #expect(object.retroreflectivity == 0.5)
    }

    @Test("fromJSON restores retroreflectivity")
    func fromJSONRestoresRetroreflectivity() {
        let source = MeshPhysicalMaterial(parameters: .init(retroreflectivity: 0.25))
        let json = source.toJSON()
        let object = MeshPhysicalMaterial()
        object.fromJSON(json)
        #expect((json["retroreflectivity"] as? CGFloat) == 0.25)
        #expect(object.retroreflectivity == 0.25)
    }

    @Test("reflectivity and ior")
    func reflectivityAndIOR() {
        let material = MeshPhysicalMaterial()
        expectClose(material.ior, 1.5)
        expectClose(material.reflectivity, 0.5)
        material.reflectivity = 0.2
        expectClose(material.ior, (1 + 0.4 * 0.2) / (1 - 0.4 * 0.2))
        material.ior = 1.5
        expectClose(material.reflectivity, 0.5)
    }

    @Test("version bumps on shader-affecting thresholds")
    func versionBumps() {
        let material = MeshPhysicalMaterial()
        material.clearcoat = 0.5
        material.transmission = 0.5
        material.anisotropy = 0.5
        material.sheen = 0.5
        #expect(material.version == 4)
        material.clearcoat = 0.75
        material.transmission = 0.75
        #expect(material.version == 4)
        material.sheen = 0
        #expect(material.version == 5)
    }

    @Test("iridescenceThicknessRange")
    func iridescenceThicknessRange() {
        let material = MeshPhysicalMaterial()
        #expect(material.iridescenceThicknessRange == [100, 400])
        material.iridescenceThicknessRange = [50, 150]
        #expect(material.iridescenceThicknessMinimum == 50)
        #expect(material.iridescenceThicknessMaximum == 150)
    }
}
