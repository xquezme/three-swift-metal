---
title: "ColorKeyframeTrack"
sidebar_label: "ColorKeyframeTrack"
description: "A track for color keyframe values."
---

```swift title="Declaration"
public final class ColorKeyframeTrack: KeyframeTrack
```

A track for color keyframe values.

```js
const track = new THREE.ColorKeyframeTrack( '.material.color', [ 0, 1 ], [ 0, 0, 0, 1, 0, 0 ] );
```

```swift
let track = ColorKeyframeTrack(".material.color", [0, 1], [0, 0, 0, 1, 0, 0])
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

Defined in `Sources/ThreeAnimation/Tracks/ColorKeyframeTrack.swift` and module `ThreeAnimation`.

