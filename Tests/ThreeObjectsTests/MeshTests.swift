import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Mesh")
struct MeshTests {
    @Test("Extending")
    func extending() {
        let mesh = Mesh()
        let base: Object3D = mesh
        #expect(base === mesh)
    }

    @Test("Instancing")
    func instancing() {
        let object = Mesh()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Mesh()
        #expect(object.type == "Mesh")
    }

    @Test("isMesh")
    func isMesh() {
        let object = Mesh()
        #expect(object.isMesh)
    }

    @Test("copy/material")
    func copyMaterial() {
        let mesh1 = Mesh()
        mesh1.materialArray = [Material()]
        let copy1 = mesh1.clone()
        #expect(copy1.materialArray != nil)
        #expect(copy1.materialArray?[0] === mesh1.materialArray?[0])
        copy1.materialArray?.append(Material())
        #expect(mesh1.materialArray?.count == 1)

        let mesh2 = Mesh()
        mesh2.material = Material()
        let copy2 = mesh2.clone()
        #expect(mesh2.material === copy2.material)
    }

    @Test("defaults")
    func defaults() {
        let mesh = Mesh()
        #expect(mesh.geometry.boundingBox == nil)
        #expect(mesh.geometry.boundingSphere == nil)
        #expect(mesh.material is MeshBasicMaterial)
        #expect(mesh.materialArray == nil)
        #expect(mesh.morphTargetDictionary == nil)
        #expect(mesh.morphTargetInfluences == nil)
        #expect(mesh.count == 1)
        #expect(mesh.geometry.attributes.isEmpty)
    }

    @Test("constructor")
    func constructor() {
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        #expect(mesh.geometry === geometry)
        #expect(mesh.material === material)

        let arrayMesh = Mesh(geometry, [material])
        #expect(arrayMesh.materialArray?.count == 1)
        #expect(arrayMesh.materialArray?[0] === material)
    }

    @Test("copy")
    func copy() {
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshStandardMaterial()
        let source = Mesh(geometry, material)
        source.name = "source"
        source.position.set(1, 2, 3)
        source.morphTargetInfluences = [0.25]
        source.morphTargetDictionary = ["smile": 0]

        let copy = Mesh()
        copy.copy(source)
        #expect(copy.geometry === geometry)
        #expect(copy.material === material)
        #expect(copy.name == "source")
        #expect(copy.position.equals(Vector3(1, 2, 3)))
        #expect(copy.morphTargetInfluences == [0.25])
        #expect(copy.morphTargetDictionary == ["smile": 0])
        #expect(copy.morphTargetInfluences != nil)
    }

    @Test("morphTargets")
    func morphTargets() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3))
        let morph = Float32BufferAttribute([1, 0, 0, 0, 1, 0], 3)
        morph.name = "target"
        geometry.morphAttributes["position"] = [morph]
        let mesh = Mesh(geometry)
        #expect(mesh.morphTargetInfluences == [0])
        #expect(mesh.morphTargetDictionary == ["target": 0])

        mesh.morphTargetInfluences = [0.5]
        var position = Vector3()
        mesh.getVertexPosition(0, &position)
        expectClose(position, Vector3(0.5, 0, 0), tolerance: 1e-4)
    }

    @Test("raycast/range")
    func raycastRange() {
        let geometry = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial(parameters: .init(side: DoubleSide))
        let mesh = Mesh(geometry, material)
        let raycaster = Raycaster()
        var intersections: [Raycaster.Intersection] = []

        raycaster.ray.origin.set(0, 0, 0)
        raycaster.ray.direction.set(1, 0, 0)
        raycaster.near = 100
        raycaster.far = 200

        mesh.matrixWorld.identity()
        mesh.position.setX(150)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)

        mesh.matrixWorld.identity()
        mesh.position.setX(raycaster.near)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)

        mesh.matrixWorld.identity()
        mesh.position.setX(raycaster.far)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)

        mesh.matrixWorld.identity()
        mesh.position.setX(150)
        mesh.scale.setY(9999)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)

        mesh.matrixWorld.identity()
        mesh.position.setX(-9999)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(intersections.isEmpty)

        mesh.matrixWorld.identity()
        mesh.position.setX(9999)
        mesh.updateMatrixWorld(true)
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(intersections.isEmpty)
    }

    @Test("raycast")
    func raycast() {
        let geometry = PlaneGeometry()
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        let raycaster = Raycaster()
        raycaster.ray.origin.set(-0.25, 0.25, 1)
        raycaster.ray.direction.set(0, 0, -1)

        var intersections: [Raycaster.Intersection] = []
        _ = mesh.raycast(raycaster, &intersections)
        #expect(intersections.count == 1)
        guard let intersection = intersections.first else { return }
        #expect(intersection.object === mesh)
        expectClose(intersection.distance, 1)
        expectClose(intersection.point, Vector3(-0.25, 0.25, 0))
        #expect(intersection.faceIndex == 0)
        guard let face = intersection.face as? BufferGeometry.Face else {
            Issue.record("missing face")
            return
        }
        #expect(face.a == 0)
        #expect(face.b == 2)
        #expect(face.c == 1)
        #expect(intersection.uv != nil)
        if let uv = intersection.uv {
            expectClose(uv, Vector2(0.25, 0.75))
        }
    }

    @Test("raycast/backface")
    func raycastBackface() {
        let geometry = PlaneGeometry()
        let mesh = Mesh(geometry, MeshBasicMaterial(parameters: .init(side: BackSide)))
        let raycaster = Raycaster(Vector3(-0.25, 0.25, 1), Vector3(0, 0, -1))
        var intersections: [Raycaster.Intersection] = []
        _ = mesh.raycast(raycaster, &intersections)
        #expect(intersections.isEmpty)

        mesh.material.side = DoubleSide
        intersections.removeAll()
        _ = mesh.raycast(raycaster, &intersections)
        #expect(intersections.count == 1)
    }

    @Test("bounds")
    func bounds() {
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        var box = Box3()
        box.setFromObject(mesh)
        expectClose(box.min, Vector3(-0.5, -0.5, -0.5))
        expectClose(box.max, Vector3(0.5, 0.5, 0.5))

        mesh.position.set(2, 0, 0)
        var precise = Box3()
        precise.setFromObject(mesh, true)
        expectClose(precise.min, Vector3(1.5, -0.5, -0.5))
        expectClose(precise.max, Vector3(2.5, 0.5, 0.5))
    }
}
