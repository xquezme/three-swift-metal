import Testing
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("ThreeDSL factories and scene modifiers")
struct DSLExtensionsTests {
    @Test("Material parameter factories preserve class parameter values")
    func materialParameters() {
        let basic = Material.basic(parameters: .init(vertexColors: true, color: 0x112233))
        #expect(basic.type == "MeshBasicMaterial")
        #expect(basic.vertexColors)
        #expect(basic.color == Color(0x112233))

        let phong = Material.phong(
            parameters: .init(
                vertexColors: true,
                clipShadows: true,
                color: 0x445566,
                specular: 0x778899,
                shininess: 12,
                emissive: 0x223344,
                emissiveIntensity: 0.5,
                flatShading: true,
            )
        )
        #expect(phong.type == "MeshPhongMaterial")
        #expect(phong.vertexColors)
        #expect(phong.clipShadows)
        #expect(phong.color == Color(0x445566))
        #expect(phong.specular == Color(0x778899))
        #expect(phong.shininess == 12)
        #expect(phong.emissive == Color(0x223344))
        #expect(phong.emissiveIntensity == 0.5)
        #expect(phong.flatShading)

        let standard = Material.standard(
            parameters: .init(
                color: 0x55d9ff,
                roughness: 0.2,
                metalness: 0.4,
                emissive: 0x102030,
                emissiveIntensity: 0.75,
            )
        )
        #expect(standard.type == "MeshStandardMaterial")
        #expect(standard.color == Color(0x55d9ff))
        #expect(standard.roughness == 0.2)
        #expect(standard.metalness == 0.4)
        #expect(standard.emissive == Color(0x102030))
        #expect(standard.emissiveIntensity == 0.75)

        let physical = Material.physical(
            parameters: .init(
                color: 0x0f8fb8,
                roughness: 0.2,
                metalness: 0.55,
                emissive: 0x112233,
                emissiveIntensity: 0.5,
                clearcoat: 1,
                clearcoatRoughness: 0.07,
                iridescence: 1,
                iridescenceIOR: 1.45,
                iridescenceThicknessMinimum: 140,
                iridescenceThicknessMaximum: 480,
                sheen: 0.4,
                sheenColor: 0xff5a3a,
                sheenRoughness: 0.45,
            )
        )
        #expect(physical.type == "MeshPhysicalMaterial")
        #expect(physical.color == Color(0x0f8fb8))
        #expect(physical.roughness == 0.2)
        #expect(physical.metalness == 0.55)
        #expect(physical.emissive == Color(0x112233))
        #expect(physical.emissiveIntensity == 0.5)
        #expect(physical.clearcoat == 1)
        #expect(physical.clearcoatRoughness == 0.07)
        #expect(physical.iridescence == 1)
        #expect(physical.iridescenceIOR == 1.45)
        #expect(physical.iridescenceThicknessMinimum == 140)
        #expect(physical.iridescenceThicknessMaximum == 480)
        #expect(physical.sheen == 0.4)
        #expect(physical.sheenColor == Color(0xff5a3a))
        #expect(physical.sheenRoughness == 0.45)
    }

    @Test("Light factories match class constructors and defaults")
    func lightFactories() {
        let ambient = Object3D.ambientLight()
        #expect(ambient.type == "AmbientLight")
        #expect(ambient.color == Color(0xffffff))
        #expect(ambient.intensity == 1)

        let hemisphere = Object3D.hemisphereLight(
            skyColor: 0xffffbb,
            groundColor: 0x080820,
            intensity: 0.5,
        )
        #expect(hemisphere.type == "HemisphereLight")
        #expect(hemisphere.color == Color(0xffffbb))
        #expect(hemisphere.groundColor == Color(0x080820))
        #expect(hemisphere.intensity == 0.5)
        let hemisphereDefault = Object3D.hemisphereLight(skyColor: 0xffffff)
        #expect(hemisphereDefault.groundColor == HemisphereLight(0xffffff).groundColor)
        #expect(hemisphereDefault.intensity == HemisphereLight(0xffffff).intensity)

        let directional = Object3D.directionalLight(color: 0xfff2d8, intensity: 3)
        #expect(directional.type == "DirectionalLight")
        #expect(directional.color == Color(0xfff2d8))
        #expect(directional.intensity == 3)

        let point = Object3D.pointLight(color: 0xff0000, intensity: 2, distance: 100, decay: 0)
        #expect(point.type == "PointLight")
        #expect(point.color == Color(0xff0000))
        #expect(point.intensity == 2)
        #expect(point.distance == 100)
        #expect(point.decay == 0)

        let map = Texture()
        let spot = Object3D.spotLight(
            color: 0xffffff,
            intensity: 2,
            distance: 10,
            angle: 0.5,
            penumbra: 0.25,
            decay: 1,
            map: map,
        )
        #expect(spot.type == "SpotLight")
        #expect(spot.intensity == 2)
        #expect(spot.distance == 10)
        #expect(spot.angle == 0.5)
        #expect(spot.penumbra == 0.25)
        #expect(spot.decay == 1)
        #expect(spot.map === map)

        let spotDefault = Object3D.spotLight()
        #expect(spotDefault.angle == .pi / 3)
        #expect(spotDefault.penumbra == 0)
        #expect(spotDefault.decay == 2)
        #expect(spotDefault.distance == 0)
        #expect(spotDefault.map == nil)
    }

    @Test("Scene modifiers set properties and return the scene")
    func sceneModifiers() {
        let texture = Texture()
        let scene = Scene {
            Mesh(geometry: .box(), material: .basic())
        }
        .background(Color(0x102030))
        .environment(texture)
        .fog(Fog(0x445566, 2, 50))

        #expect((scene.background as? Color)?.getHex() == 0x102030)
        #expect(scene.environment === texture)
        #expect((scene.fog as? Fog)?.color == Color(0x445566))
        #expect((scene.fog as? Fog)?.near == 2)
        #expect((scene.fog as? Fog)?.far == 50)
        #expect(scene.children.count == 1)
    }

    @Test("Grid helper factory matches the class helper")
    func gridHelperFactory() {
        let helper = Object3D.gridHelper(
            size: 10,
            divisions: 20,
            color1: 0xc1c1c1,
            color2: 0x8d8d8d,
        )
        let reference = GridHelper(10, 20, 0xc1c1c1, 0x8d8d8d)

        #expect(helper.type == "GridHelper")
        let helperPosition = helper.geometry.getAttribute("position") as? BufferAttribute
        let referencePosition = reference.geometry.getAttribute("position") as? BufferAttribute
        #expect(helperPosition?.count == referencePosition?.count)
        #expect(helperPosition?.itemSize == referencePosition?.itemSize)
        #expect(helper.geometry.getAttribute("color") != nil)
        #expect(helper.material is LineBasicMaterial)
    }
}
