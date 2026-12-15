import CoreGraphics
import Testing
import ThreeAnimation
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("SkeletonUtils")
struct SkeletonUtilsTests {
    private func makeSkeleton(_ name: String) -> (SkinnedMesh, Skeleton, Bone, Bone) {
        let root = Bone()
        root.name = name
        let child = Bone()
        child.name = "\(name)Child"
        child.position.y = 1
        root.add(child)
        let skeleton = Skeleton([root, child])
        let mesh = SkinnedMesh()
        mesh.name = "mesh"
        mesh.skeleton = skeleton
        mesh.add(root)
        mesh.updateMatrixWorld(true)
        return (mesh, skeleton, root, child)
    }

    @Test("Clones skinned meshes with cloned bones")
    func clonesSkinnedMesh() {
        let (mesh, skeleton, root, _) = makeSkeleton("hip")
        let clone = SkeletonUtils.clone(mesh)
        guard let clonedMesh = clone as? SkinnedMesh else {
            Issue.record("Expected a cloned SkinnedMesh")
            return
        }
        #expect(clonedMesh !== mesh)
        #expect(clonedMesh.skeleton.bones.count == skeleton.bones.count)
        #expect(clonedMesh.skeleton.bones[0] !== root)
        #expect(clonedMesh.skeleton.bones[0].name == "hip")
        #expect(clonedMesh.bindMatrix == mesh.bindMatrix)
    }

    @Test("Retargets bone rotations using a source name map")
    func retargetsSkeleton() {
        let (_, sourceSkeleton, sourceRoot, _) = makeSkeleton("sourceHip")
        let targetRoot = Bone()
        targetRoot.name = "hip"
        let targetChild = Bone()
        targetChild.name = "child"
        targetChild.position.y = 1
        targetRoot.add(targetChild)
        let targetSkeleton = Skeleton([targetRoot, targetChild])
        targetSkeleton.pose()
        sourceRoot.quaternion.setFromAxisAngle(Vector3(0, 1, 0), CGFloat.pi / 2)
        sourceSkeleton.bones[1].quaternion.setFromAxisAngle(Vector3(1, 0, 0), CGFloat.pi / 4)
        sourceRoot.updateMatrixWorld(true)
        var options = SkeletonUtils.RetargetOptions()
        options.names = ["hip": "sourceHip", "child": "sourceHipChild"]
        options.preserveBonePositions = false
        SkeletonUtils.retarget(targetSkeleton, sourceSkeleton, options: options)
        #expect(abs(targetRoot.quaternion.y) > 0.1)
        #expect(abs(targetChild.quaternion.x) > 0.1)
        #expect(targetRoot.position.y == 0)
    }

    @Test("Retargets a clip from source bones")
    func retargetsClip() {
        let (sourceMesh, _, sourceRoot, _) = makeSkeleton("root")
        let targetMesh = SkinnedMesh()
        let targetRoot = Bone()
        targetRoot.name = "root"
        targetMesh.skeleton = Skeleton([targetRoot])
        let track = QuaternionKeyframeTrack(
            ".bones[root].quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, 0, 0.7071068, 0.7071068],
        )
        let clip = AnimationClip("spin", 1, [track])
        var options = SkeletonUtils.RetargetOptions()
        options.names = ["root": "root"]
        let converted = SkeletonUtils.retargetClip(targetMesh, sourceMesh, clip, options: options)
        #expect(converted.name == "spin")
        #expect(converted.tracks.count == 1)
        let convertedTrack = converted.tracks.first as? QuaternionKeyframeTrack
        #expect(convertedTrack?.times.count == (convertedTrack?.values.count ?? 0) / 4)
        #expect(converted.duration > 0)
        #expect(sourceRoot.name == "root")
    }
}
