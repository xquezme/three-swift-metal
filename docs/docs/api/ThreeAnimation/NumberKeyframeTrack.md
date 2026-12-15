---
title: "NumberKeyframeTrack"
sidebar_label: "NumberKeyframeTrack"
description: "A track for numeric keyframe values."
---

```swift title="Declaration"
public final class NumberKeyframeTrack: KeyframeTrack
```

A track for numeric keyframe values.

```js
const track = new THREE.NumberKeyframeTrack( '.material.opacity', [ 0, 1 ], [ 0, 0.5 ] );
```

```swift
let track = NumberKeyframeTrack(".material.opacity", [0, 1], [0, 0.5])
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

The keyframe values.

### ValueTypeName

```swift title="Declaration"
public override var ValueTypeName: String
```

Defined in `Sources/ThreeAnimation/Tracks/NumberKeyframeTrack.swift` and module `ThreeAnimation`.

