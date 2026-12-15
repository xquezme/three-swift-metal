---
title: "AnimationClip"
sidebar_label: "AnimationClip"
description: "A reusable set of keyframe tracks that represents an animation."
---

```swift title="Declaration"
public final class AnimationClip
```

A reusable set of keyframe tracks that represents an animation.

```js
const track = new THREE.VectorKeyframeTrack( '.position', [ 0, 1 ], [ 0, 0, 0, 1, 2, 3 ] );
const clip = new THREE.AnimationClip( 'Action', 1, [ track ] );
```

```swift
let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
let clip = AnimationClip("Action", 1, [track])
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ name: String = "",
    _ duration: CGFloat = -1,
    _ tracks: [KeyframeTrack] = [],
    _ blendMode: AnimationBlendMode = NormalAnimationBlendMode,
)
```

Creates a new animation clip.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The clip name.

### tracks

```swift title="Declaration"
public var tracks: [KeyframeTrack]
```

The keyframe tracks of this clip.

### duration

```swift title="Declaration"
public var duration: CGFloat
```

The clip duration in seconds.

### blendMode

```swift title="Declaration"
public var blendMode: AnimationBlendMode
```

How the clip blends with other active animations.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the clip.

### userData

```swift title="Declaration"
public var userData: [String: Any]
```

Custom data stored with the clip.

## Methods

### parse

```swift title="Declaration"
public static func parse(_ json: [String: Any]) throws -> AnimationClip
```

Creates an animation clip from serialized JSON.

### toJSON

```swift title="Declaration"
public static func toJSON(_ clip: AnimationClip) -> [String: Any]
```

Serializes the given animation clip into JSON.

### CreateFromMorphTargetSequence

```swift title="Declaration"
public static func CreateFromMorphTargetSequence(
    _ name: String,
    _ morphTargetSequence: [any GeometryAttribute],
    _ fps: CGFloat,
    _ noLoop: Bool = false,
) -> AnimationClip
```

Creates a clip from a sequence of morph targets.

### findByName

```swift title="Declaration"
public static func findByName(_ clips: [AnimationClip], _ name: String) -> AnimationClip?
```

Returns a clip by name from a clip array or an animated object.

### findByName (2)

```swift title="Declaration"
public static func findByName(_ object: Object3D, _ name: String) -> AnimationClip?
```

Returns a clip by name from an object's `animations` list.

### CreateClipsFromMorphTargetSequences

```swift title="Declaration"
public static func CreateClipsFromMorphTargetSequences(
    _ morphTargets: [any GeometryAttribute],
    _ fps: CGFloat,
    _ noLoop: Bool = false,
) -> [AnimationClip]
```

Creates clips from morph target sequences grouped by name prefix.

### resetDuration

```swift title="Declaration"
public func resetDuration() -> Self
```

Sets the clip duration to the duration of its longest track.

### trim

```swift title="Declaration"
public func trim() -> Self
```

Trims all tracks to the clip duration.

### validate

```swift title="Declaration"
public func validate() -> Bool
```

Returns `true` when all tracks are valid.

### optimize

```swift title="Declaration"
public func optimize() -> Self
```

Optimizes every track by removing redundant keyframes.

### clone

```swift title="Declaration"
public func clone() -> AnimationClip
```

Returns a new clip with copied values from this instance.

### toJSON (2)

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes this clip into JSON.

Defined in `Sources/ThreeAnimation/Mixer/AnimationClip.swift` and module `ThreeAnimation`.

