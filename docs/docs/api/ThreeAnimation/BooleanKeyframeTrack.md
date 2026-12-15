---
title: "BooleanKeyframeTrack"
sidebar_label: "BooleanKeyframeTrack"
description: "A track for boolean keyframe values."
---

```swift title="Declaration"
public final class BooleanKeyframeTrack: KeyframeTrack
```

A track for boolean keyframe values.

```js
const track = new THREE.BooleanKeyframeTrack( '.visible', [ 0, 1 ], [ true, false ] );
```

```swift
let track = BooleanKeyframeTrack(".visible", [0, 1], [true, false])
```

## Initializers

### init

```swift title="Declaration"
public init(_ name: String, _ times: [CGFloat], _ values: [Bool])
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### values

```swift title="Declaration"
public var values: [Bool]
```

The keyframe values.

### ValueTypeName

```swift title="Declaration"
public override var ValueTypeName: String
```

### DefaultInterpolation

```swift title="Declaration"
public override class var DefaultInterpolation: InterpolationMode
```

### supportedInterpolations

```swift title="Declaration"
public override class var supportedInterpolations: [InterpolationMode]
```

Defined in `Sources/ThreeAnimation/Tracks/BooleanKeyframeTrack.swift` and module `ThreeAnimation`.

