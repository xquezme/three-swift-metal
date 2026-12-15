import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("Scene")
struct SceneTests {
    @Test("Extending")
    func extending() {
        let object = Scene()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Scene()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("isScene")
    func isScene() {
        let object = Scene()
        #expect(object.isScene)
    }

    @Test("defaults")
    func defaults() {
        let scene = Scene()
        #expect(scene.type == "Scene")
        #expect(scene.background == nil)
        #expect(scene.environment == nil)
        #expect(scene.fog == nil)
        #expect(scene.backgroundBlurriness == 0)
        #expect(scene.backgroundIntensity == 1)
        #expect(scene.backgroundRotation == Euler())
        #expect(scene.environmentIntensity == 1)
        #expect(scene.environmentRotation == Euler())
        #expect(scene.overrideMaterial == nil)
        #expect(scene.autoUpdate)
    }

    @Test("background")
    func background() {
        let scene = Scene()
        scene.background = Color(0x112233)
        #expect((scene.background as? Color)?.getHex() == 0x112233)

        let texture = Texture()
        scene.background = texture
        #expect(scene.background as? Texture === texture)

        scene.backgroundBlurriness = 0.5
        scene.backgroundIntensity = 2
        scene.backgroundRotation.set(1, 2, 3)
        #expect(scene.backgroundBlurriness == 0.5)
        #expect(scene.backgroundIntensity == 2)
        #expect(scene.backgroundRotation.x == 1)
    }

    @Test("fog")
    func fog() {
        let scene = Scene()
        let fog = Fog(0xcccccc, 10, 15)
        scene.fog = fog
        #expect(scene.fog as? Fog === fog)
        #expect((scene.fog as? Fog)?.near == 10)

        let exp2 = FogExp2(0xcccccc, 0.002)
        scene.fog = exp2
        #expect(scene.fog as? FogExp2 === exp2)
        #expect((scene.fog as? FogExp2)?.density == 0.002)
    }

    @Test("environment")
    func environment() {
        let scene = Scene()
        let texture = Texture()
        scene.environment = texture
        scene.environmentIntensity = 0.5
        scene.environmentRotation.set(0.1, 0.2, 0.3)
        #expect(scene.environment === texture)
        #expect(scene.environmentIntensity == 0.5)
        #expect(scene.environmentRotation.y == 0.2)

        scene.overrideMaterial = MeshBasicMaterial()
        #expect(scene.overrideMaterial is MeshBasicMaterial)
    }

    @Test("copy")
    func copy() {
        let source = Scene()
        source.background = Color(0x112233)
        source.backgroundBlurriness = 0.25
        source.backgroundIntensity = 2
        source.backgroundRotation.set(1, 2, 3)
        source.environment = Texture()
        source.environmentIntensity = 0.5
        source.environmentRotation.set(4, 5, 6)
        source.fog = Fog(0xcccccc, 10, 15)
        source.overrideMaterial = MeshBasicMaterial()
        source.autoUpdate = false

        let copy = Scene()
        copy.copy(source)
        #expect((copy.background as? Color)?.getHex() == 0x112233)
        #expect(copy.backgroundBlurriness == 0.25)
        #expect(copy.backgroundIntensity == 2)
        #expect(copy.backgroundRotation.x == 1)
        #expect(copy.environment != nil)
        #expect(copy.environment !== source.environment)
        #expect(copy.environmentIntensity == 0.5)
        #expect(copy.environmentRotation.y == 5)
        #expect(copy.fog as? Fog !== source.fog as? Fog)
        #expect((copy.fog as? Fog)?.near == 10)
        #expect(copy.overrideMaterial !== source.overrideMaterial)
        #expect(copy.overrideMaterial is MeshBasicMaterial)
        #expect(copy.autoUpdate == false)

        source.background = Texture()
        copy.copy(source)
        #expect(copy.background as? Texture !== source.background as? Texture)
    }

    @Test("hierarchy")
    func hierarchy() {
        let scene = Scene()
        let group = Group()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(group)
        group.add(mesh)
        #expect(group.parent === scene)
        #expect(mesh.parent === group)
        #expect(scene.children.contains { $0 === group })
        #expect(group.children.contains { $0 === mesh })
        mesh.name = "cube"
        #expect(scene.getObjectByName("cube") === mesh)

        var box = Box3()
        box.setFromObject(scene)
        #expect(!box.isEmpty())
        mesh.position.set(2, 0, 0)
        var moved = Box3()
        moved.setFromObject(scene)
        expectClose(moved.min, Vector3(1.5, -0.5, -0.5))
    }

    @Test("toJSON")
    func toJSON() {
        let scene = Scene()
        scene.fog = Fog(0xcccccc, 10, 15)
        scene.backgroundBlurriness = 0.5
        scene.backgroundIntensity = 2
        scene.backgroundRotation.set(1, 2, 3)
        scene.environmentIntensity = 0.25
        scene.environmentRotation.set(4, 5, 6)

        let json = scene.toJSON()
        guard let object = json["object"] as? [String: Any] else {
            Issue.record("missing object")
            return
        }
        #expect(object["type"] as? String == "Scene")
        #expect(object["fog"] is [String: Any])
        #expect(object["backgroundBlurriness"] as? CGFloat == 0.5)
        #expect(object["backgroundIntensity"] as? CGFloat == 2)
        #expect((object["backgroundRotation"] as? [Any])?.count == 4)
        #expect(object["environmentIntensity"] as? CGFloat == 0.25)
    }
}
