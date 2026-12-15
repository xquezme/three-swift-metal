import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

func expectAnimationClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-4) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectAnimationClose(_ actual: Vector3, _ expected: Vector3, tolerance: CGFloat = 1e-4) {
    expectAnimationClose(actual.x, expected.x, tolerance: tolerance)
    expectAnimationClose(actual.y, expected.y, tolerance: tolerance)
    expectAnimationClose(actual.z, expected.z, tolerance: tolerance)
}

@MainActor
func createAnimationFixture() -> (
    root: Object3D,
    mixer: AnimationMixer,
    track: NumberKeyframeTrack,
    clip: AnimationClip,
    animationAction: AnimationAction
) {
    let root = Object3D()
    let mixer = AnimationMixer(root)
    let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
    let clip = AnimationClip("clip1", 1000, [track])
    let animationAction = mixer.clipAction(clip)
    return (root, mixer, track, clip, animationAction)
}

@MainActor
func createTwoAnimationsFixture() -> (
    root: Object3D,
    mixer: AnimationMixer,
    track: NumberKeyframeTrack,
    clip: AnimationClip,
    animationAction: AnimationAction,
    track2: NumberKeyframeTrack,
    clip2: AnimationClip,
    animationAction2: AnimationAction
) {
    let root = Object3D()
    let mixer = AnimationMixer(root)
    let track = NumberKeyframeTrack(".rotation[x]", [0, 1000], [0, 360])
    let clip = AnimationClip("clip1", 1000, [track])
    let animationAction = mixer.clipAction(clip)

    let track2 = NumberKeyframeTrack(".rotation[y]", [0, 1000], [0, 360])
    let clip2 = AnimationClip("clip2", 1000, [track2])
    let animationAction2 = mixer.clipAction(clip2)

    return (root, mixer, track, clip, animationAction, track2, clip2, animationAction2)
}
