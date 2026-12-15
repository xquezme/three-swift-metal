import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeObjects

@MainActor
@Suite("MorphBlendMesh")
struct MorphBlendMeshTests {
    @Test("Creates the default animation")
    func defaultAnimation() {
        let mesh = MorphBlendMesh()
        #expect(mesh.type == "MorphBlendMesh")
        let animation = mesh.animationsMap["__default"]
        #expect(animation != nil)
        #expect(animation?.weight == 1)
        #expect(mesh.animationsList.count == 1)
        #expect(animation?.start == 0)
        #expect(animation?.end == -1)
    }

    @Test("Manages animation parameters")
    func animationParameters() {
        let mesh = MorphBlendMesh()
        mesh.createAnimation("walk", start: 2, end: 12, fps: 20)
        let animation = mesh.animationsMap["walk"]
        #expect(animation?.length == 11)
        #expect(abs((animation?.duration ?? 0) - 0.5) < 1e-5)
        mesh.setAnimationFPS("walk", 25)
        #expect(animation?.fps == 25)
        #expect(abs((animation?.duration ?? 0) - 0.4) < 1e-5)
        mesh.setAnimationDuration("walk", 2)
        #expect(animation?.duration == 2)
        #expect(animation?.fps == 5)
        mesh.setAnimationWeight("walk", weight: 0.25)
        #expect(animation?.weight == 0.25)
        mesh.setAnimationTime("walk", 0.75)
        #expect(mesh.getAnimationTime("walk") == 0.75)
        #expect(mesh.getAnimationDuration("walk") == 2)
        #expect(mesh.getAnimationDuration("missing") == -1)
        mesh.setAnimationDirectionBackward("walk")
        #expect(animation?.direction == -1)
        #expect(animation?.directionBackwards == true)
        mesh.setAnimationDirectionForward("walk")
        #expect(animation?.direction == 1)
        #expect(animation?.directionBackwards == false)
        mesh.playAnimation("walk")
        #expect(animation?.active == true)
        #expect(animation?.time == 0)
        mesh.stopAnimation("walk")
        #expect(animation?.active == false)
    }

    @Test("Advances active animations and updates morph influences")
    func updatesInfluences() {
        let mesh = MorphBlendMesh()
        mesh.morphTargetInfluences = [0, 0, 0]
        mesh.createAnimation("walk", start: 0, end: 2, fps: 30)
        mesh.setAnimationWeight("walk", weight: 0.5)
        mesh.playAnimation("walk")
        mesh.update(0.02)
        #expect(mesh.morphTargetInfluences?[0] == 0.5)
        mesh.update(0.05)
        let influences = mesh.morphTargetInfluences ?? []
        #expect(influences[0] >= 0 && influences[0] <= 0.5)
        #expect(influences[1] >= 0 && influences[1] <= 0.5)
        let mirrored = MorphBlendMesh()
        mirrored.morphTargetInfluences = [0, 0]
        mirrored.createAnimation("ping", start: 0, end: 1, fps: 10)
        mirrored.playAnimation("ping")
        mirrored.animationsMap["ping"]?.mirroredLoop = true
        mirrored.update(0.5)
        #expect(mirrored.animationsMap["ping"]?.direction == -1)
        #expect(mirrored.animationsMap["ping"]?.directionBackwards == true)
    }

    @Test("Creates animations from morph target names")
    func autoAnimations() {
        let mesh = MorphBlendMesh()
        mesh.morphTargetDictionary = ["walk_0": 0, "walk_1": 1, "run_0": 2, "idle": 3]
        mesh.autoCreateAnimations(24)
        #expect(mesh.firstAnimation == "walk")
        #expect(mesh.animationsMap["walk"]?.start == 0)
        #expect(mesh.animationsMap["walk"]?.end == 1)
        #expect(mesh.animationsMap["run"]?.start == 2)
        #expect(mesh.animationsMap["run"]?.end == 2)
        #expect(mesh.animationsMap["run"]?.fps == 24)
    }
}
