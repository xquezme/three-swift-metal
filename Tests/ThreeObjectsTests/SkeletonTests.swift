import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Skeleton")
struct SkeletonTests {
    @Test("Instancing")
    func instancing() {
        let object = Skeleton()
        #expect(object.bones.isEmpty)
        #expect(object.boneInverses.isEmpty)
        #expect(object.boneMatrices.isEmpty)
        #expect(!object.uuid.isEmpty)
        #expect(object.boneTexture == nil)
        #expect(object.previousBoneTexture == nil)
    }

    @Test("dispose")
    func dispose() {
        let object = Skeleton()
        object.dispose()
    }

    @Test("calculateInverses")
    func calculateInverses() {
        let root = Bone()
        root.position.set(1, 2, 3)
        root.updateMatrixWorld()
        let skeleton = Skeleton([root])
        #expect(skeleton.boneInverses.count == 1)
        var expectedInverse = root.matrixWorld
        expectedInverse.invert()
        expectMatrixClose(skeleton.boneInverses[0], expectedInverse)
        #expect(skeleton.boneMatrices.count == 16)
    }

    @Test("update")
    func update() {
        let root = Bone()
        root.position.set(1, 0, 0)
        let child = Bone()
        child.position.set(0, 2, 0)
        root.add(child)
        root.updateMatrixWorld(true)

        let skeleton = Skeleton([root, child])
        root.position.set(3, 0, 0)
        root.updateMatrixWorld(true)
        skeleton.update()

        #expect(skeleton.boneMatrices.count == 32)
        var first = Matrix4()
        first.fromArray(skeleton.boneMatrices, 0)
        // Offset matrix = boneWorld * inverseBind = translate(2, 0, 0)
        #expect(first.elements[12] == 2)
        #expect(first.elements[13] == 0)
        var second = Matrix4()
        second.fromArray(skeleton.boneMatrices, 16)
        #expect(second.elements[12] == 2)
        #expect(second.elements[13] == 0)
    }

    @Test("pose")
    func pose() {
        let bone = Bone()
        bone.position.set(1, 2, 3)
        bone.updateMatrixWorld()
        let skeleton = Skeleton([bone])
        bone.position.set(7, 8, 9)
        bone.updateMatrixWorld()
        skeleton.pose()
        expectClose(bone.position, Vector3(1, 2, 3))
        bone.matrixWorld.decompose(&bone.position, &bone.quaternion, &bone.scale)
    }

    @Test("clone")
    func clone() {
        let bone = Bone()
        bone.name = "root"
        let skeleton = Skeleton([bone])
        let copy = skeleton.clone()
        #expect(copy.bones.count == 1)
        #expect(copy.bones[0] === bone)
        #expect(copy.uuid != skeleton.uuid)
        #expect(copy.boneInverses.count == 1)
    }

    @Test("getBoneByName")
    func getBoneByName() {
        let first = Bone()
        first.name = "first"
        let second = Bone()
        second.name = "second"
        let skeleton = Skeleton([first, second])
        #expect(skeleton.getBoneByName("first") === first)
        #expect(skeleton.getBoneByName("second") === second)
        #expect(skeleton.getBoneByName("missing") == nil)
    }

    @Test("computeBoneTexture")
    func computeBoneTexture() {
        let bone = Bone()
        let skeleton = Skeleton([bone])
        skeleton.computeBoneTexture()
        guard let texture = skeleton.boneTexture else {
            Issue.record("missing bone texture")
            return
        }
        #expect(texture.width == 4)
        #expect(texture.height == 4)
        #expect(texture.format == RGBAFormat)
        #expect(texture.type == FloatType)
        skeleton.dispose()
        #expect(skeleton.boneTexture == nil)
    }

    @Test("toJSON")
    func toJSON() {
        let bone = Bone()
        let skeleton = Skeleton([bone])
        let json = skeleton.toJSON()
        #expect(json["uuid"] as? String == skeleton.uuid)
        guard let bones = json["bones"] as? [String] else {
            Issue.record("missing bones")
            return
        }
        #expect(bones == [bone.uuid])
        guard let inverses = json["boneInverses"] as? [[CGFloat]] else {
            Issue.record("missing boneInverses")
            return
        }
        #expect(inverses.count == 1)
        #expect(inverses[0].count == 16)
    }
}
