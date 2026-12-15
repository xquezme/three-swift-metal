import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SkinnedMesh")
struct SkinnedMeshTests {
    @Test("Extending")
    func extending() {
        let skinnedMesh = SkinnedMesh()
        let root: Object3D = skinnedMesh
        let mesh: Mesh = skinnedMesh
        #expect(root === skinnedMesh)
        #expect(mesh === skinnedMesh)
    }

    @Test("Instancing")
    func instancing() {
        let object = SkinnedMesh()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = SkinnedMesh()
        #expect(object.type == "SkinnedMesh")
    }

    @Test("bindMode")
    func bindMode() {
        let object = SkinnedMesh()
        #expect(object.bindMode == AttachedBindMode)
    }

    @Test("isSkinnedMesh")
    func isSkinnedMesh() {
        let object = SkinnedMesh()
        #expect(object.isSkinnedMesh)
    }

    @Test("defaults")
    func defaults() {
        let object = SkinnedMesh()
        #expect(object.isMesh)
        #expect(object.bindMatrix.equals(Matrix4()))
        #expect(object.bindMatrixInverse.equals(Matrix4()))
        #expect(object.boundingBox == nil)
        #expect(object.boundingSphere == nil)
        #expect(object.skeleton.bones.isEmpty)
    }

    @Test("bind")
    func bind() {
        let bone = Bone()
        bone.position.set(1, 0, 0)
        bone.updateMatrixWorld()
        let skeleton = Skeleton([bone])
        let skinned = SkinnedMesh()
        skinned.bind(skeleton)
        #expect(skinned.skeleton === skeleton)
        #expect(skinned.bindMatrix.equals(skinned.matrixWorld))
        #expect(skinned.bindMatrixInverse.equals(Matrix4()))
        #expect(skeleton.boneInverses.count == 1)

        let customMatrix = translationMatrix(2, 0, 0)
        skinned.bind(skeleton, customMatrix)
        #expect(skinned.bindMatrix.equals(customMatrix))
        var expectedInverse = customMatrix
        expectedInverse.invert()
        expectMatrixClose(skinned.bindMatrixInverse, expectedInverse)
    }

    @Test("applyBoneTransform")
    func applyBoneTransform() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0], 3))
        geometry.setAttribute("skinIndex", Uint16BufferAttribute([0, 0, 0, 0, 0, 0, 0, 0], 4))
        geometry.setAttribute("skinWeight", Float32BufferAttribute([1, 0, 0, 0, 1, 0, 0, 0], 4))

        let bone = Bone()
        let skeleton = Skeleton([bone])
        let skinned = SkinnedMesh(geometry, MeshBasicMaterial())
        skinned.bind(skeleton)

        var vertex = Vector3()
        skinned.getVertexPosition(0, &vertex)
        expectClose(vertex, Vector3(0, 0, 0))

        bone.position.set(10, 0, 0)
        bone.updateMatrixWorld()
        skinned.getVertexPosition(0, &vertex)
        expectClose(vertex, Vector3(10, 0, 0))

        var homogeneous = Vector4(0, 0, 0, 1)
        skinned.applyBoneTransform(0, &homogeneous)
        expectClose(homogeneous.x, 10)
        expectClose(homogeneous.w, 1)
    }

    @Test("normalizeSkinWeights")
    func normalizeSkinWeights() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0], 3))
        geometry.setAttribute("skinIndex", Uint16BufferAttribute([0, 1, 0, 0], 4))
        geometry.setAttribute("skinWeight", Float32BufferAttribute([2, 2, 0, 0], 4))
        let skinned = SkinnedMesh(geometry, MeshBasicMaterial())
        skinned.normalizeSkinWeights()
        guard let weights = geometry.attributes["skinWeight"] as? BufferAttribute else {
            Issue.record("missing skinWeight")
            return
        }
        expectClose(weights.getX(0), 0.5)
        expectClose(weights.getY(0), 0.5)
        expectClose(weights.getZ(0), 0)
        expectClose(weights.getW(0), 0)
    }

    @Test("computeBoundingBox")
    func computeBoundingBox() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 2, 0, 0], 3))
        geometry.setAttribute("skinIndex", Uint16BufferAttribute([0, 0, 0, 0, 0, 0, 0, 0], 4))
        geometry.setAttribute("skinWeight", Float32BufferAttribute([1, 0, 0, 0, 1, 0, 0, 0], 4))

        let bone = Bone()
        let skeleton = Skeleton([bone])
        let skinned = SkinnedMesh(geometry, MeshBasicMaterial())
        skinned.bind(skeleton)
        skinned.computeBoundingBox()
        skinned.computeBoundingSphere()
        expectClose(skinned.boundingBox?.min ?? Vector3(), Vector3(0, 0, 0))
        expectClose(skinned.boundingBox?.max ?? Vector3(), Vector3(2, 0, 0))
        expectClose(skinned.boundingSphere?.center ?? Vector3(), Vector3(1, 0, 0))
        expectClose(skinned.boundingSphere?.radius ?? 0, 1)
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        let skinned = SkinnedMesh()
        skinned.position.set(1, 2, 3)
        skinned.updateMatrixWorld(true)
        var expected = skinned.matrixWorld
        expected.invert()
        expectMatrixClose(skinned.bindMatrixInverse, expected)

        skinned.bindMode = DetachedBindMode
        skinned.updateMatrixWorld(true)
        #expect(skinned.bindMatrixInverse.equals(Matrix4()))
    }

    @Test("copy")
    func copy() {
        let source = SkinnedMesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        source.bindMode = DetachedBindMode
        source.bindMatrix = translationMatrix(1, 0, 0)
        source.bindMatrixInverse = source.bindMatrix
        source.boundingBox = Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1))
        source.boundingSphere = Sphere(Vector3(), 2)
        let copy = SkinnedMesh()
        copy.copy(source)
        #expect(copy.bindMode == DetachedBindMode)
        #expect(copy.bindMatrix.equals(source.bindMatrix))
        #expect(copy.boundingBox?.equals(source.boundingBox ?? Box3()) == true)
        #expect(copy.boundingSphere?.equals(source.boundingSphere ?? Sphere()) == true)
        #expect(copy.skeleton === source.skeleton)
        #expect(copy.geometry === source.geometry)
        #expect(copy.material === source.material)
    }
}
