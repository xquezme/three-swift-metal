import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SelectionBox")
struct SelectionBoxTests {
    @Test("Selects meshes inside a perspective selection box")
    func perspectiveSelection() {
        let scene = Scene()
        let near = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(near)
        let far = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        far.position.x = 10
        scene.add(far)
        scene.updateMatrixWorld(true)
        let camera = PerspectiveCamera(60, 1, 0.1, 1000)
        camera.position.z = 5
        camera.updateMatrixWorld(true)
        let box = SelectionBox(camera, scene)
        #expect(box.deep == CGFloat.greatestFiniteMagnitude)
        #expect(box.collection.isEmpty)
        let selected = box.select(Vector3(-0.5, -0.5, 0), Vector3(0.5, 0.5, 0))
        #expect(selected.count == 1)
        #expect(selected.first === near)
        #expect(box.startPoint.x == -0.5)
        #expect(box.endPoint.y == 0.5)
    }

    @Test("Selects meshes inside an orthographic selection box")
    func orthographicSelection() {
        let scene = Scene()
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        scene.updateMatrixWorld(true)
        let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
        camera.position.z = 5
        camera.updateMatrixWorld(true)
        let box = SelectionBox(camera, scene, deep: 50)
        let selected = box.select(Vector3(-0.5, -0.5, 0), Vector3(0.5, 0.5, 0))
        #expect(selected.count == 1)
        #expect(selected.first === mesh)
        let empty = box.select(Vector3(0.8, 0.8, 0), Vector3(0.9, 0.9, 0))
        #expect(empty.isEmpty)
    }

    @Test("Selects instanced mesh instances")
    func instancedSelection() {
        let scene = Scene()
        let instanced = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
        var matrix = Matrix4()
        instanced.setMatrixAt(0, matrix)
        matrix.makeTranslation(10, 0, 0)
        instanced.setMatrixAt(1, matrix)
        scene.add(instanced)
        scene.updateMatrixWorld(true)
        let camera = PerspectiveCamera(60, 1, 0.1, 1000)
        camera.position.z = 5
        camera.updateMatrixWorld(true)
        let box = SelectionBox(camera, scene)
        let selected = box.select(Vector3(-0.5, -0.5, 0), Vector3(0.5, 0.5, 0))
        #expect(selected.isEmpty)
        #expect(box.instances[instanced.uuid] == [0])
    }
}
