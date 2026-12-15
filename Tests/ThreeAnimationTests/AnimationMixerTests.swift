import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let zero3 = Vector3(0, 0, 0)
private let one3 = Vector3(1, 1, 1)
private let two3 = Vector3(2, 2, 2)

@MainActor
private func getClips(
    _ pos1: Vector3,
    _ pos2: Vector3,
    _ scale1: Vector3,
    _ scale2: Vector3,
    _ duration: CGFloat,
) -> [AnimationClip] {
    var clips: [AnimationClip] = []
    let scaleTrack = VectorKeyframeTrack(
        ".scale",
        [0, duration],
        [scale1.x, scale1.y, scale1.z, scale2.x, scale2.y, scale2.z],
    )
    clips.append(AnimationClip("scale", duration, [scaleTrack]))
    let positionTrack = VectorKeyframeTrack(
        ".position",
        [0, duration],
        [pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z],
    )
    clips.append(AnimationClip("position", duration, [positionTrack]))
    return clips
}

@MainActor
@Suite("AnimationMixer")
struct AnimationMixerTests {
    @Test("Extending")
    func extending() {
        let object = AnimationMixer()
        let base: EventDispatcher = object
        #expect(base === object, "AnimationMixer extends from EventDispatcher")
    }

    @Test("Instancing")
    func instancing() {
        let object = AnimationMixer()
        #expect(object.time == 0)
        #expect(object.timeScale == 1)
        #expect(object.getRoot() == nil)
        #expect(object.stats.actions.total == 0)
    }

    @Test("stopAllAction")
    func stopAllAction() {
        let object = Object3D()
        let animMixer = AnimationMixer(object)
        let clips = getClips(zero3, one3, two3, one3, 1)
        let actionA = animMixer.clipAction(clips[0])
        let actionB = animMixer.clipAction(clips[1])

        actionA.play()
        actionB.play()
        animMixer.update(0.1)
        animMixer.stopAllAction()

        #expect(!actionA.isRunning() && !actionB.isRunning(), "All actions stopped")
        #expect(
            object.position.x == 0 && object.position.y == 0 && object.position.z == 0,
            "Position reset as expected",
        )
        #expect(
            object.scale.x == 1 && object.scale.y == 1 && object.scale.z == 1,
            "Scale reset as expected",
        )
    }

    @Test("getRoot")
    func getRoot() {
        let object = Object3D()
        let animMixer = AnimationMixer(object)
        #expect((animMixer.getRoot() as? Object3D) === object, "Get original root object")
    }

    @Test("clipAction reuses actions")
    func clipActionReuse() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let clip = AnimationClip("clip", 1, [])
        let action = mixer.clipAction(clip)
        #expect(mixer.clipAction(clip) === action)
        #expect(mixer.existingAction(clip) === action)
        #expect(mixer.stats.actions.total == 1)
        #expect(mixer.stats.actions.inUse == 0)
        action.play()
        #expect(mixer.stats.actions.inUse == 1)

        let additive = mixer.clipAction(clip, nil, AdditiveAnimationBlendMode)
        #expect(additive !== action)
        #expect(additive.blendMode == AdditiveAnimationBlendMode)
        #expect(mixer.existingAction(clip) === additive)
    }

    @Test("clipAction by name")
    func clipActionByName() {
        let root = Object3D()
        let clip = AnimationClip("clip1", 1, [])
        root.animations.append(clip)
        let mixer = AnimationMixer(root)
        let action = mixer.clipAction("clip1")
        #expect(action != nil)
        #expect(action?.getClip() === clip)
        #expect(mixer.existingAction("clip1") === action)
        #expect(mixer.clipAction("missing") == nil)
    }

    @Test("update and setTime")
    func updateAndSetTime() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 2, 4, 6])
        let clip = AnimationClip("move", 1, [track])
        let action = mixer.clipAction(clip)
        action.play()

        mixer.update(0.5)
        expectAnimationClose(root.position, Vector3(1, 2, 3))
        #expect(mixer.time == 0.5)

        mixer.setTime(0.25)
        expectAnimationClose(root.position, Vector3(0.5, 1, 1.5))
        #expect(mixer.time == 0.25)
    }

    @Test("timeScale scales update")
    func timeScaleScalesUpdate() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 1], [0, 360])
        let clip = AnimationClip("rotate", 1, [track])
        mixer.clipAction(clip).play()
        mixer.timeScale = 2
        mixer.update(0.25)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-2)
        #expect(mixer.time == 0.5)
    }

    @Test("loop and finished events")
    func events() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 0.5], [0, 360])
        let clip = AnimationClip("rotate", 0.5, [track])
        let action = mixer.clipAction(clip)
        action.setLoop(LoopRepeat, 2)
        action.play()

        var loopDeltas: [Int] = []
        var finishedDirections: [Int] = []
        var finishedAction: AnimationAction?

        let loopToken = mixer.addEventListener("loop") { event in
            if let delta = event["loopDelta"] as? Int {
                loopDeltas.append(delta)
            }
            #expect((event["action"] as? AnimationAction) === action)
        }
        mixer.addEventListener("finished") { event in
            finishedAction = event["action"] as? AnimationAction
            if let direction = event["direction"] as? Int {
                finishedDirections.append(direction)
            }
        }

        mixer.update(0.5)
        #expect(loopDeltas == [1])
        mixer.update(0.5)
        #expect(finishedDirections == [1])
        #expect(finishedAction === action)
        #expect(!action.isRunning())

        mixer.removeEventListener("loop", loopToken)
        action.reset().play()
        mixer.update(1)
        #expect(!finishedDirections.isEmpty)
    }

    @Test("uncacheClip")
    func uncacheClip() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let clip = AnimationClip(
            "clip",
            1,
            [VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 1, 1])],
        )
        let action = mixer.clipAction(clip)
        action.play()
        mixer.update(0.5)
        #expect(mixer.stats.actions.total == 1)
        #expect(mixer.stats.bindings.total == 1)

        action.stop()
        mixer.uncacheClip(clip)

        #expect(mixer.existingAction(clip) == nil)
        #expect(mixer.stats.actions.total == 0)
        #expect(mixer.stats.bindings.total == 0)
        #expect(root.position.x == 0)
    }

    @Test("quaternion track playback")
    func quaternionPlayback() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let halfAngle = CGFloat.pi / 4
        let track = QuaternionKeyframeTrack(
            ".quaternion",
            [0, 1],
            [0, 0, 0, 1, 0, sin(halfAngle), 0, cos(halfAngle)],
        )
        let clip = AnimationClip("rotate", 1, [track])
        mixer.clipAction(clip).play()
        mixer.update(0.5)
        expectAnimationClose(root.quaternion.y, sin(CGFloat.pi / 8), tolerance: 1e-3)
        expectAnimationClose(root.quaternion.w, cos(CGFloat.pi / 8), tolerance: 1e-3)
    }

    @Test("color track playback")
    func colorPlayback() {
        let material = MeshBasicMaterial()
        let mesh = Mesh(BoxGeometry(), material)
        let mixer = AnimationMixer(mesh)
        let track = ColorKeyframeTrack(
            ".material.color",
            [0, 1],
            [1, 0, 0, 0, 0, 1],
        )
        let clip = AnimationClip("color", 1, [track])
        mixer.clipAction(clip).play()
        mixer.update(0.5)
        expectAnimationClose(material.color.r, 0.5, tolerance: 1e-2)
        expectAnimationClose(material.color.g, 0, tolerance: 1e-2)
        expectAnimationClose(material.color.b, 0.5, tolerance: 1e-2)
    }

    @Test("boolean track playback")
    func booleanPlayback() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
        let clip = AnimationClip("visibility", 1, [track])
        let action = mixer.clipAction(clip)
        action.setLoop(LoopOnce)
        action.clampWhenFinished = true
        action.play()
        #expect(root.visible == true)
        mixer.update(1)
        #expect(root.visible == false)
    }

    @Test("animation object group root")
    func animationObjectGroupRoot() {
        let objectA = Object3D()
        let objectB = Object3D()
        let group = AnimationObjectGroup(objectA, objectB)
        let mixer = AnimationMixer(group)
        let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 2, 0, 0])
        let clip = AnimationClip("move", 1, [track])
        let action = mixer.clipAction(clip)
        action.play()
        mixer.update(0.5)
        expectAnimationClose(objectA.position, Vector3(1, 0, 0))
        expectAnimationClose(objectB.position, Vector3(1, 0, 0))
        action.stop()
        expectAnimationClose(objectA.position, Vector3(0, 0, 0))
        expectAnimationClose(objectB.position, Vector3(0, 0, 0))
    }

    @Test("uncacheRoot and uncacheAction")
    func uncacheRootAndAction() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let clipA = AnimationClip(
            "a",
            1,
            [VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 1, 1])],
        )
        let clipB = AnimationClip(
            "b",
            1,
            [VectorKeyframeTrack(".scale", [0, 1], [1, 1, 1, 2, 2, 2])],
        )
        let actionA = mixer.clipAction(clipA)
        let actionB = mixer.clipAction(clipB)
        actionA.play()
        actionB.play()
        mixer.update(0.5)

        mixer.uncacheAction(clipA)
        #expect(mixer.existingAction(clipA) == nil)
        #expect(mixer.existingAction(clipB) === actionB)

        mixer.uncacheRoot(root)
        #expect(mixer.existingAction(clipB) == nil)
        #expect(mixer.stats.actions.total == 0)
        #expect(mixer.stats.bindings.total == 0)
    }
}
