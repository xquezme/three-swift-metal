---
title: "QuaternionKeyframeTrack"
sidebar_label: "QuaternionKeyframeTrack"
description: "A track for quaternion keyframe values."
---

```swift title="Declaration"
public final class QuaternionKeyframeTrack: KeyframeTrack
```

A track for quaternion keyframe values.

```js
const track = new THREE.QuaternionKeyframeTrack( '.quaternion', [ 0, 1 ], [ 0, 0, 0, 1, 0, 0, 1, 0 ] );
```

```swift
let track = QuaternionKeyframeTrack(".quaternion", [0, 1], [0, 0, 0, 1, 0, 0, 1, 0])
```

## Initializers

### init

```swift title="Declaration"
public override init(
    _ name: String,
    _ times: [CGFloat],
    _ values: [CGFloat],
    _ interpolation: InterpolationMode? = nil,
)
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### values

```swift title="Declaration"
public var values: [CGFloat]
```

The keyframe values stored as a flat array.

### ValueTypeName

```swift title="Declaration"
public override var ValueTypeName: String
```

### supportedInterpolations

```swift title="Declaration"
public override class var supportedInterpolations: [InterpolationMode]
```

## Methods

### createInterpolant

```swift title="Declaration"
public override func createInterpolant(_ result: [CGFloat]? = nil) -> any Interpolant
```

Defined in `Sources/ThreeAnimation/Tracks/QuaternionKeyframeTrack.swift` and module `ThreeAnimation`.

