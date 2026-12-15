import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("MorphAnimMesh")
struct MorphAnimMeshTests {
    @Test("Plays, updates, and reverses a named clip")
    func playback() throws {
        let mesh = MorphAnimMesh()
        #expect(mesh.isMorphAnimMesh)
        #expect(mesh.type == "MorphAnimMesh")
        let track = NumberKeyframeTrack(".morphTargetInfluences[0]", [0, 1], [0, 1])
        let clip = AnimationClip("run", 1, [track])
        mesh.animations = [clip]
        try mesh.playAnimation("run", fps: 24)
        #expect(mesh.activeAction != nil)
        #expect(mesh.activeAction?.timeScale == 24)
        mesh.updateAnimation(0.5)
        #expect(mesh.mixer.time > 0.45)
        mesh.setDirectionBackward()
        #expect(mesh.mixer.timeScale == -1)
        mesh.setDirectionForward()
        #expect(mesh.mixer.timeScale == 1)
        #expect(throws: (any Error).self) {
            try mesh.playAnimation("missing", fps: 24)
        }
    }

    @Test("Copy creates a fresh mixer")
    func copyMesh() throws {
        let mesh = MorphAnimMesh()
        mesh.animations = [
            AnimationClip("run", 1, [NumberKeyframeTrack(".morphTargetInfluences[0]", [0, 1], [0, 1])])
        ]
        try mesh.playAnimation("run", fps: 10)
        let copy = MorphAnimMesh().copy(mesh)
        #expect(copy.mixer !== mesh.mixer)
        #expect(copy.activeAction == nil)
        #expect(copy.animations.count == 1)
    }
}
