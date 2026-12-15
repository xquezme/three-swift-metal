import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@testable import ThreeAnimation

@MainActor
@Suite("AnimationAction")
struct AnimationActionTests {
    @Test("Instancing")
    func instancing() {
        let mixer = AnimationMixer()
        let clip = AnimationClip("nonname", -1, [])
        let animationAction = AnimationAction(mixer, clip)
        #expect(animationAction.getClip() === clip)
        #expect(animationAction.getMixer() === mixer)
    }

    @Test("Zero-duration clip does not produce an invalid loop count")
    func zeroDurationClip() {
        let mixer = AnimationMixer()
        let clip = AnimationClip("empty", -1, [])
        let action = AnimationAction(mixer, clip)
        action.play()
        mixer.update(1)
        #expect(action.time == 0)
    }

    @Test("play")
    func play() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        let animationAction2 = animationAction.play()
        #expect(animationAction === animationAction2, "AnimationAction.play can be chained.")
        #expect(animationAction.isScheduled())
        #expect(fixture.mixer._actions.contains { $0 === animationAction })
    }

    @Test("stop")
    func stop() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        animationAction.play()
        let animationAction2 = animationAction.stop()
        #expect(animationAction === animationAction2, "AnimationAction.stop can be chained.")
        #expect(!animationAction.isScheduled())
        #expect(!animationAction.isRunning())
    }

    @Test("reset")
    func reset() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        animationAction.play()
        let animationAction2 = animationAction.stop()
        #expect(animationAction === animationAction2, "AnimationAction.reset can be chained.")
        #expect(animationAction2.paused == false, "AnimationAction.reset() sets paused false")
        #expect(animationAction2.enabled == true, "AnimationAction.reset() sets enabled true")
        #expect(animationAction2.time == 0, "AnimationAction.reset() resets time.")
        #expect(animationAction2._loopCount == -1, "AnimationAction.reset() resets loopcount.")
        #expect(animationAction2._startTime == nil, "AnimationAction.reset() removes starttime.")
    }

    @Test("isRunning")
    func isRunning() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        #expect(!animationAction.isRunning(), "When an animation is just made, it is not running.")
        animationAction.play()
        #expect(animationAction.isRunning(), "When an animation is started, it is running.")
        animationAction.stop()
        #expect(!animationAction.isRunning(), "When an animation is stopped, it is not running.")
        animationAction.play()
        animationAction.paused = true
        #expect(!animationAction.isRunning(), "When an animation is paused, it is not running.")
        animationAction.paused = false
        animationAction.enabled = false
        #expect(!animationAction.isRunning(), "When an animation is not enabled, it is not running.")
        animationAction.enabled = true
        #expect(animationAction.isRunning(), "When an animation is enabled, it is running.")
    }

    @Test("isScheduled")
    func isScheduled() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        #expect(!animationAction.isScheduled(), "When an animation is just made, it is not scheduled.")
        animationAction.play()
        #expect(animationAction.isScheduled(), "When an animation is started, it is scheduled.")
        fixture.mixer.update(1)
        #expect(animationAction.isScheduled(), "When an animation is updated, it is scheduled.")
        animationAction.stop()
        #expect(!animationAction.isScheduled(), "When an animation is stopped, it isn't scheduled anymore.")
    }

    @Test("startAt")
    func startAt() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        animationAction.startAt(2)
        animationAction.play()
        #expect(!animationAction.isRunning(), "When an animation is started at a specific time, it is not running.")
        #expect(animationAction.isScheduled(), "When an animation is started at a specific time, it is scheduled.")
        fixture.mixer.update(1)
        #expect(
            !animationAction.isRunning(),
            "When an animation is started at a specific time and the interval is not passed, it is not running.",
        )
        #expect(
            animationAction.isScheduled(),
            "When an animation is started at a specific time and the interval is not passed, it is scheduled.",
        )
        fixture.mixer.update(1)
        #expect(
            animationAction.isRunning(),
            "When an animation is started at a specific time and the interval is passed, it is running.",
        )
        #expect(
            animationAction.isScheduled(),
            "When an animation is started at a specific time and the interval is passed, it is scheduled.",
        )
        animationAction.stop()
        #expect(!animationAction.isRunning(), "When an animation is stopped, it is not running.")
        #expect(!animationAction.isScheduled(), "When an animation is stopped, it is not scheduled.")
    }

    @Test("setLoop LoopOnce")
    func setLoopLoopOnce() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        animationAction.setLoop(LoopOnce)
        animationAction.play()
        #expect(animationAction.isRunning(), "When an animation is started, it is running.")
        fixture.mixer.update(500)
        #expect(animationAction.isRunning(), "When an animation is in the first loop, it is running.")
        fixture.mixer.update(500)
        #expect(!animationAction.isRunning(), "When an animation is ended, it is not running.")
        fixture.mixer.update(500)
        #expect(!animationAction.isRunning(), "When an animation is ended, it is not running.")
    }

    @Test("setLoop LoopRepeat")
    func setLoopLoopRepeat() {
        let fixture = createAnimationFixture()
        let root = fixture.root
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        animationAction.setLoop(LoopRepeat, 3)
        animationAction.play()
        #expect(animationAction.isRunning(), "When an animation is started, it is running.")
        mixer.update(750)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        #expect(animationAction.isRunning(), "When an animation is in the first loop, it is running.")
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        #expect(
            animationAction.isRunning(),
            "When an animation is in second loop when in looprepeat 3 times, it is running.",
        )
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        #expect(
            animationAction.isRunning(),
            "When an animation is in third loop when in looprepeat 3 times, it is running.",
        )
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        #expect(
            !animationAction.isRunning(),
            "When an animation ended his third loop when in looprepeat 3 times, it stays not running anymore.",
        )
    }

    @Test("setLoop LoopPingPong")
    func setLoopLoopPingPong() {
        let fixture = createAnimationFixture()
        let root = fixture.root
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        animationAction.setLoop(LoopPingPong, 3)
        animationAction.play()
        #expect(animationAction.isRunning(), "When an animation is started, it is running.")
        mixer.update(750)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        #expect(animationAction.isRunning(), "When an animation is in the first loop, it is running.")
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
        #expect(
            animationAction.isRunning(),
            "When an animation is in second loop when in looprepeat 3 times, it is running.",
        )
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        #expect(
            animationAction.isRunning(),
            "When an animation is in third loop when in looprepeat 3 times, it is running.",
        )
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        #expect(
            !animationAction.isRunning(),
            "When an animation ended his fourth loop when in looprepeat 3 times, it stays not running anymore.",
        )
    }

    @Test("setEffectiveWeight")
    func setEffectiveWeight() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        #expect(animationAction.getEffectiveWeight() == 1, "When an animation is created, EffectiveWeight is 1.")
        animationAction.setEffectiveWeight(0.3)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.3)
    }

    @Test("setEffectiveWeight - disabled")
    func setEffectiveWeightDisabled() {
        let fixture = createAnimationFixture()
        let animationAction = fixture.animationAction
        #expect(animationAction.getEffectiveWeight() == 1, "When an animation is created, EffectiveWeight is 1.")
        animationAction.enabled = false
        animationAction.setEffectiveWeight(0.3)
        #expect(
            animationAction.getEffectiveWeight() == 0,
            "When EffectiveWeight is set to 0.3 when disabled, EffectiveWeight is 0.",
        )
    }

    @Test("setEffectiveWeight - over duration")
    func setEffectiveWeightOverDuration() {
        let fixture = createAnimationFixture()
        let root = fixture.root
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        animationAction.setEffectiveWeight(0.5)
        animationAction.play()
        mixer.update(500)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
    }

    @Test("getEffectiveWeight")
    func getEffectiveWeight() {
        var fixture = createAnimationFixture()
        #expect(
            fixture.animationAction.getEffectiveWeight() == 1,
            "When an animation is created, EffectiveWeight is 1.",
        )
        fixture.animationAction.setEffectiveWeight(0.3)
        expectAnimationClose(fixture.animationAction.getEffectiveWeight(), 0.3)

        fixture = createAnimationFixture()
        #expect(
            fixture.animationAction.getEffectiveWeight() == 1,
            "When an animation is created, EffectiveWeight is 1.",
        )
        fixture.animationAction.enabled = false
        fixture.animationAction.setEffectiveWeight(0.3)
        #expect(
            fixture.animationAction.getEffectiveWeight() == 0,
            "When EffectiveWeight is set to 0.3 when disabled, EffectiveWeight is 0.",
        )
    }

    @Test("fadeIn")
    func fadeIn() {
        let fixture = createAnimationFixture()
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        animationAction.fadeIn(1000)
        animationAction.play()
        #expect(
            animationAction.getEffectiveWeight() == 1,
            "When an animation fadeIn is started, EffectiveWeight is 1.",
        )
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.25)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.5)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.75)
        mixer.update(500)
        expectAnimationClose(animationAction.getEffectiveWeight(), 1)
    }

    @Test("fadeOut")
    func fadeOut() {
        let fixture = createAnimationFixture()
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        animationAction.fadeOut(1000)
        animationAction.play()
        #expect(
            animationAction.getEffectiveWeight() == 1,
            "When an animation fadeOut is started, EffectiveWeight is 1.",
        )
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.75)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.5)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.25)
        mixer.update(500)
        #expect(animationAction.getEffectiveWeight() == 0)
    }

    @Test("crossFadeFrom")
    func crossFadeFrom() {
        let fixture = createTwoAnimationsFixture()
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        let animationAction2 = fixture.animationAction2
        animationAction.crossFadeFrom(animationAction2, 1000, false)
        animationAction.play()
        animationAction2.play()
        #expect(
            animationAction.getEffectiveWeight() == 1,
            "When an animation crossFadeFrom is started, EffectiveWeight is 1.",
        )
        #expect(
            animationAction2.getEffectiveWeight() == 1,
            "When an animation crossFadeFrom is started, EffectiveWeight is 1.",
        )
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.25)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.75)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.5)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.5)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.75)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.25)
        mixer.update(500)
        expectAnimationClose(animationAction.getEffectiveWeight(), 1)
        #expect(animationAction2.getEffectiveWeight() == 0)
    }

    @Test("crossFadeTo")
    func crossFadeTo() {
        let fixture = createTwoAnimationsFixture()
        let mixer = fixture.mixer
        let animationAction = fixture.animationAction
        let animationAction2 = fixture.animationAction2
        animationAction2.crossFadeTo(animationAction, 1000, false)
        animationAction.play()
        animationAction2.play()
        #expect(
            animationAction.getEffectiveWeight() == 1,
            "When an animation crossFadeFrom is started, EffectiveWeight is 1.",
        )
        #expect(
            animationAction2.getEffectiveWeight() == 1,
            "When an animation crossFadeFrom is started, EffectiveWeight is 1.",
        )
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.25)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.75)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.5)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.5)
        mixer.update(250)
        expectAnimationClose(animationAction.getEffectiveWeight(), 0.75)
        expectAnimationClose(animationAction2.getEffectiveWeight(), 0.25)
        mixer.update(500)
        expectAnimationClose(animationAction.getEffectiveWeight(), 1)
        #expect(animationAction2.getEffectiveWeight() == 0)
    }

    @Test("getMixer")
    func getMixer() {
        let fixture = createAnimationFixture()
        let mixer2 = fixture.animationAction.getMixer()
        #expect(fixture.mixer === mixer2, "mixer should be returned by getMixer.")
    }

    @Test("getClip")
    func getClip() {
        let fixture = createAnimationFixture()
        let clip2 = fixture.animationAction.getClip()
        #expect(fixture.clip === clip2, "clip should be returned by getClip.")
    }

    @Test("getRoot")
    func getRoot() {
        let fixture = createAnimationFixture()
        let root2 = fixture.animationAction.getRoot() as? Object3D
        #expect(fixture.root === root2, "root should be returned by getRoot.")
    }

    @Test("StartAt when already executed once")
    func startAtWhenAlreadyExecutedOnce() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 750], [0, 270])
        let clip = AnimationClip("clip1", 750, [track])

        let animationAction = mixer.clipAction(clip)
        animationAction.setLoop(LoopOnce)
        animationAction.clampWhenFinished = true
        animationAction.play()
        mixer.addEventListener("finished") { _ in
            animationAction.timeScale *= -1
            animationAction.paused = false
            animationAction.startAt(mixer.time + 2000).play()
        }

        mixer.update(250)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        mixer.update(2000)
        expectAnimationClose(root.rotation.x, 270, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        mixer.update(1)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        mixer.update(1000)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)
        mixer.update(250)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-3)
    }

    @Test("LoopRepeat with timeScale reversal during first loop")
    func loopRepeatTimeScaleReversal() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
        let clip = AnimationClip("clip1", 1000, [track])

        let animationAction = mixer.clipAction(clip)
        animationAction.setLoop(LoopRepeat, .infinity)
        animationAction.play()

        mixer.update(500)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-3)

        mixer.timeScale = -1

        mixer.update(250)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)

        mixer.update(250)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
    }

    @Test("LoopPingPong with timeScale reversal during first loop")
    func loopPingPongTimeScaleReversal() {
        let root = Object3D()
        let mixer = AnimationMixer(root)
        let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
        let clip = AnimationClip("clip1", 1000, [track])

        let animationAction = mixer.clipAction(clip)
        animationAction.setLoop(LoopPingPong, .infinity)
        animationAction.play()

        mixer.update(500)
        expectAnimationClose(root.rotation.x, 180, tolerance: 1e-3)

        mixer.timeScale = -1

        mixer.update(250)
        expectAnimationClose(root.rotation.x, 90, tolerance: 1e-3)

        mixer.update(250)
        expectAnimationClose(root.rotation.x, 0, tolerance: 1e-3)
    }
}
