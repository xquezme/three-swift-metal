import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("InstancedMesh")
struct InstancedMeshTests {
    @Test("Extending")
    func extending() {
        let object = InstancedMesh()
        let mesh: Mesh = object
        let root: Object3D = object
        #expect(mesh === object)
        #expect(root === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = InstancedMesh()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("isInstancedMesh")
    func isInstancedMesh() {
        let object = InstancedMesh()
        #expect(object.isInstancedMesh)
        #expect(object.isMesh)
    }

    @Test("dispose")
    func dispose() {
        let object = InstancedMesh()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let object = InstancedMesh()
        #expect(object.type == "InstancedMesh")
        #expect(object.count == 0)
        #expect(object.instanceMatrix.itemSize == 16)
        #expect(object.instanceMatrix.count == 0)
        #expect(object.instanceColor == nil)
        #expect(object.morphTexture == nil)
        #expect(object.boundingBox == nil)
        #expect(object.boundingSphere == nil)
    }

    @Test("setMatrixAt/getMatrixAt")
    func matrices() {
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 3)
        #expect(mesh.count == 3)
        #expect(mesh.instanceMatrix.count == 3)

        let matrix = translationMatrix(2, 3, 4)
        mesh.setMatrixAt(1, matrix)
        var result = Matrix4()
        mesh.getMatrixAt(1, &result)
        expectMatrixClose(result, matrix)
        #expect(mesh.getMatrixAt(0).equals(Matrix4()))
        expectMatrixClose(mesh.getMatrixAt(1), matrix)
    }

    @Test("setColorAt/getColorAt")
    func colors() {
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
        var color = Color()
        mesh.getColorAt(0, &color)
        #expect(color == Color(1, 1, 1))

        mesh.setColorAt(1, Color(1, 0, 0))
        #expect(mesh.instanceColor != nil)
        #expect(mesh.instanceColor?.itemSize == 3)
        mesh.getColorAt(1, &color)
        expectClose(color.r, 1)
        expectClose(color.g, 0)
        expectClose(color.b, 0)
        mesh.getColorAt(0, &color)
        #expect(color == Color(1, 1, 1))
    }

    @Test("computeBoundingBox")
    func boundingBox() {
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
        mesh.setMatrixAt(0, translationMatrix(-2, 0, 0))
        mesh.setMatrixAt(1, translationMatrix(4, 0, 0))
        mesh.computeBoundingBox()
        expectClose(mesh.boundingBox?.min ?? Vector3(), Vector3(-2.5, -0.5, -0.5))
        expectClose(mesh.boundingBox?.max ?? Vector3(), Vector3(4.5, 0.5, 0.5))

        mesh.computeBoundingSphere()
        #expect(mesh.boundingSphere != nil)
        if let sphere = mesh.boundingSphere {
            #expect(!sphere.isEmpty())
        }
    }

    @Test("raycast")
    func raycast() {
        let mesh = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
        mesh.setMatrixAt(0, translationMatrix(0, 0, 0))
        mesh.setMatrixAt(1, translationMatrix(3, 0, 0))
        mesh.updateMatrixWorld(true)

        let raycaster = Raycaster(Vector3(3, 0, 2), Vector3(0, 0, -1))
        var intersections: [Raycaster.Intersection] = []
        _ = mesh.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)
        if let hit = intersections.first {
            #expect(hit.instanceId == 1)
            #expect(hit.object === mesh)
            expectClose(hit.distance, 1.5)
        }
    }

    @Test("morphTexture")
    func morphTexture() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3))
        let morph = Float32BufferAttribute([1, 0, 0, 0, 1, 0], 3)
        morph.name = "target"
        geometry.morphAttributes["position"] = [morph]

        let mesh = InstancedMesh(geometry, MeshBasicMaterial(), 2)
        let source = Mesh(geometry)
        source.morphTargetInfluences = [0.25]
        mesh.setMorphAt(0, source)

        guard let texture = mesh.morphTexture else {
            Issue.record("missing morph texture")
            return
        }
        #expect(texture.width == 2)
        #expect(texture.height == 2)
        #expect(texture.format == RedFormat)
        #expect(texture.type == FloatType)

        let target = Mesh(geometry)
        target.morphTargetInfluences = [0]
        mesh.getMorphAt(0, target)
        #expect(target.morphTargetInfluences == [0.25])
    }

    @Test("copy")
    func copy() {
        let source = InstancedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(), 2)
        source.setMatrixAt(0, translationMatrix(1, 2, 3))
        source.setColorAt(0, Color(1, 0, 0))
        source.computeBoundingBox()
        source.computeBoundingSphere()

        let copy = InstancedMesh()
        copy.copy(source)
        #expect(copy.count == 2)
        #expect(copy.instanceMatrix.count == 2)
        expectMatrixClose(copy.getMatrixAt(0), translationMatrix(1, 2, 3))
        #expect(copy.instanceColor != nil)
        #expect(copy.boundingBox != nil)
        #expect(copy.boundingSphere != nil)
        #expect(copy.instanceMatrix !== source.instanceMatrix)
        #expect(copy.instanceColor !== source.instanceColor)

        copy.setMatrixAt(0, translationMatrix(9, 9, 9))
        expectMatrixClose(source.getMatrixAt(0), translationMatrix(1, 2, 3))
    }
}
