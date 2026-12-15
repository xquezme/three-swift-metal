---
title: "AnimationAction"
sidebar_label: "AnimationAction"
description: "Schedules playback of an animation clip through an AnimationMixer."
---

```swift title="Declaration"
public final class AnimationAction
```

Schedules playback of an animation clip through an `AnimationMixer`.

```js
const action = mixer.clipAction( clip );
action.setLoop( THREE.LoopRepeat, 3 );
action.play();
```

```swift
let action = mixer.clipAction(clip)
action.setLoop(LoopRepeat, 3)
action.play()
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ mixer: AnimationMixer,
    _ clip: AnimationClip,
    _ localRoot: Object3D? = nil,
    _ blendMode: AnimationBlendMode? = nil,
)
```

Creates a new animation action.

## Properties

### blendMode

```swift title="Declaration"
public var blendMode: AnimationBlendMode
```

How this animation blends with other active actions.

### loop

```swift title="Declaration"
public var loop: LoopMode = LoopRepeat
```

The loop mode, set through `setLoop`.

### time

```swift title="Declaration"
public var time: CGFloat = 0
```

The local time of this action in seconds.

### timeScale

```swift title="Declaration"
public var timeScale: CGFloat = 1
```

Scaling factor for `time`.

### weight

```swift title="Declaration"
public var weight: CGFloat = 1
```

The influence of this action, between `0` and `1`.

### repetitions

```swift title="Declaration"
public var repetitions: CGFloat = .infinity
```

The number of repetitions of the clip.

### paused

```swift title="Declaration"
public var paused: Bool = false
```

Whether playback is paused.

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether the action has an effect.

### clampWhenFinished

```swift title="Declaration"
public var clampWhenFinished: Bool = false
```

Whether the action pauses on its last frame when finished.

### zeroSlopeAtStart

```swift title="Declaration"
public var zeroSlopeAtStart: Bool = true
```

Whether the interpolation ends with zero slope at the start.

### zeroSlopeAtEnd

```swift title="Declaration"
public var zeroSlopeAtEnd: Bool = true
```

Whether the interpolation ends with zero slope at the end.

## Methods

### play

```swift title="Declaration"
public func play() -> Self
```

Starts playback of the animation.

### stop

```swift title="Declaration"
public func stop() -> Self
```

Stops playback of the animation.

### reset

```swift title="Declaration"
public func reset() -> Self
```

Resets playback state.

### isRunning

```swift title="Declaration"
public func isRunning() -> Bool
```

Returns `true` if the animation is running.

### isScheduled

```swift title="Declaration"
public func isScheduled() -> Bool
```

Returns `true` when `play()` has been called.

### startAt

```swift title="Declaration"
public func startAt(_ time: CGFloat) -> Self
```

Defines the global mixer time at which the action starts.

### setLoop

```swift title="Declaration"
public func setLoop(_ mode: LoopMode, _ repetitions: CGFloat = .infinity) -> Self
```

Configures the loop mode and repetition count.

### setEffectiveWeight

```swift title="Declaration"
public func setEffectiveWeight(_ weight: CGFloat) -> Self
```

Sets the effective weight of this action.

### getEffectiveWeight

```swift title="Declaration"
public func getEffectiveWeight() -> CGFloat
```

Returns the effective weight of this action.

### fadeIn

```swift title="Declaration"
public func fadeIn(_ duration: CGFloat) -> Self
```

Fades the animation in from weight `0` to `1`.

### fadeOut

```swift title="Declaration"
public func fadeOut(_ duration: CGFloat) -> Self
```

Fades the animation out from weight `1` to `0`.

### crossFadeFrom

```swift title="Declaration"
public func crossFadeFrom(
    _ fadeOutAction: AnimationAction,
    _ duration: CGFloat,
    _ warp: Bool = false,
) -> Self
```

Fades this action in while fading the given action out.

### crossFadeTo

```swift title="Declaration"
public func crossFadeTo(
    _ fadeInAction: AnimationAction,
    _ duration: CGFloat,
    _ warp: Bool = false,
) -> AnimationAction
```

Fades this action out while fading the given action in.

### stopFading

```swift title="Declaration"
public func stopFading() -> Self
```

Stops any fading applied to this action.

### setEffectiveTimeScale

```swift title="Declaration"
public func setEffectiveTimeScale(_ timeScale: CGFloat) -> Self
```

Sets the effective time scale of this action.

### getEffectiveTimeScale

```swift title="Declaration"
public func getEffectiveTimeScale() -> CGFloat
```

Returns the effective time scale of this action.

### setDuration

```swift title="Declaration"
public func setDuration(_ duration: CGFloat) -> Self
```

Sets the duration of one loop of this action.

### syncWith

```swift title="Declaration"
public func syncWith(_ action: AnimationAction) -> Self
```

Synchronizes this action's time and time scale with another action.

### halt

```swift title="Declaration"
public func halt(_ duration: CGFloat) -> Self
```

Decelerates this action to a stop over the given duration.

### warp

```swift title="Declaration"
public func warp(_ startTimeScale: CGFloat, _ endTimeScale: CGFloat, _ duration: CGFloat) -> Self
```

Changes the playback speed from a start to an end time scale.

### stopWarping

```swift title="Declaration"
public func stopWarping() -> Self
```

Stops any scheduled warping.

### getMixer

```swift title="Declaration"
public func getMixer() -> AnimationMixer
```

Returns the mixer controlling this action.

### getClip

```swift title="Declaration"
public func getClip() -> AnimationClip
```

Returns the clip played by this action.

### getRoot

```swift title="Declaration"
public func getRoot() -> (any AnimationRoot)?
```

Returns the root object of this action.

Defined in `Sources/ThreeAnimation/Mixer/AnimationAction.swift` and module `ThreeAnimation`.

