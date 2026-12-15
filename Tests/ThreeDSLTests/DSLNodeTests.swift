import Testing
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ThreeDSL node modifiers")
struct DSLNodeTests {
    @Test("Chainable modifiers update every supported property")
    func chainableModifiers() {
        let mesh = Mesh(BoxGeometry(), MeshBasicMaterial())
        let chained =
            mesh
            .position(x: 1, y: 2, z: 3)
            .rotation(x: 0.25, y: 0.5, z: 0.75)
            .scale(2)
            .name("node")
            .visible(false)
            .castShadow()
            .receiveShadow()
            .renderOrder(7)
            .userData(["speed": 2])
            .userData("tag", "hero")

        #expect(chained === mesh)
        #expect(chained.position == Vector3(1, 2, 3))
        #expect(chained.rotation.x == 0.25)
        #expect(chained.rotation.y == 0.5)
        #expect(chained.rotation.z == 0.75)
        #expect(chained.scale == Vector3(2, 2, 2))
        #expect(chained.name == "node")
        #expect(chained.visible == false)
        #expect(chained.castShadow)
        #expect(chained.receiveShadow)
        #expect(chained.renderOrder == 7)
        #expect(chained.userData["speed"] as? Int == 2)
        #expect(chained.userData["tag"] as? String == "hero")
    }

    @Test("Vector, Euler, and component modifier variants")
    func modifierVariants() {
        let node = Object3D()
            .position(Vector3(-1, -2, -3))
            .rotation(Euler(0.1, 0.2, 0.3))
            .scale(Vector3(1, 2, 3))
            .scale(x: 4, y: 5, z: 6)
            .castShadow(false)
            .receiveShadow(false)
            .userData(["a": 1, "b": 2])
            .userData(["b": 3, "c": 4])

        #expect(node.position == Vector3(-1, -2, -3))
        #expect(node.rotation == Euler(0.1, 0.2, 0.3))
        #expect(node.scale == Vector3(4, 5, 6))
        #expect(node.castShadow == false)
        #expect(node.receiveShadow == false)
        #expect(node.userData["a"] as? Int == 1)
        #expect(node.userData["b"] as? Int == 3)
        #expect(node.userData["c"] as? Int == 4)
    }

    @Test("Modifiers work on groups, cameras, and lights")
    func modifiersOnSubclasses() {
        let group = Group()
            .position(x: 1, y: 0, z: 0)
            .name("group")
        #expect(group.position == Vector3(1, 0, 0))
        #expect(group.name == "group")

        let camera = PerspectiveCamera(50, 1, 0.1, 100)
            .rotation(x: 0, y: 0.5, z: 0)
            .name("camera")
        #expect(camera.rotation.y == 0.5)
        #expect(camera.name == "camera")

        let directional = DirectionalLight(0xffffff, 1)
            .position(x: 2, y: 3, z: 4)
            .castShadow()
        #expect(directional.position == Vector3(2, 3, 4))
        #expect(directional.castShadow)

        let ambient = AmbientLight(0xffffff, 0.5)
            .name("ambient")
            .visible(false)
        #expect(ambient.name == "ambient")
        #expect(ambient.visible == false)
    }

    @Test("Adding children returns self and accepts arrays")
    func addingChildren() {
        let a = Mesh(BoxGeometry(), MeshBasicMaterial()).name("a")
        let b = Mesh(BoxGeometry(), MeshBasicMaterial()).name("b")
        let c = Mesh(BoxGeometry(), MeshBasicMaterial()).name("c")

        let group = Group()
        let result = group.add(a).add([b, c])

        #expect(result === group)
        #expect(group.children.count == 3)
        #expect(group.children[0] === a)
        #expect(group.children[1] === b)
        #expect(group.children[2] === c)
        #expect(a.parent === group)
        #expect(b.parent === group)
        #expect(c.parent === group)
    }

    @Test("Labeled mesh initializer accepts direct geometry and material values")
    func labeledMeshInitializer() {
        let geometry = BoxGeometry(2, 3, 4)
        let material = MeshPhongMaterial(parameters: .init(color: 0x123456))
        let mesh = Mesh(geometry: geometry, material: material)

        #expect(mesh.geometry === geometry)
        #expect(mesh.material === material)
        #expect(mesh.type == "Mesh")
        #expect(mesh.isMesh)
    }

    @Test("DSL output is ordinary ThreeObjects class instances")
    func ordinaryClassInstances() {
        let scene = Scene {
            Mesh(geometry: BoxGeometry()) {
                MeshStandardMaterial(parameters: .init(color: 0x00ff00))
            }
        }

        #expect(type(of: scene) == Scene.self)
        #expect(scene.isScene)
        #expect(scene.type == "Scene")

        let mesh = scene.children.first as? Mesh
        #expect(mesh != nil)
        #expect(mesh?.type == "Mesh")
        #expect(mesh?.isMesh == true)
        #expect(mesh?.geometry is BoxGeometry)
        #expect(mesh?.material is MeshStandardMaterial)
        #expect((mesh?.material as? MeshStandardMaterial)?.color == Color(0x00ff00))

        let ordinary = Scene()
        ordinary.background = Color(0x000000)
        ordinary.add(Group())
        #expect(ordinary.children.count == 1)
        #expect((ordinary.background as? Color)?.getHex() == 0x000000)
    }
}
