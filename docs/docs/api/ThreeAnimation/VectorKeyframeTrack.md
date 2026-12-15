---
title: "VectorKeyframeTrack"
sidebar_label: "VectorKeyframeTrack"
description: "A track for vector keyframe values."
---

```swift title="Declaration"
public final class VectorKeyframeTrack: KeyframeTrack
```

A track for vector keyframe values.

```js
const track = new THREE.VectorKeyframeTrack( '.position', [ 0, 1 ], [ 0, 0, 0, 1, 2, 3 ] );
```

```swift
let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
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

Defined in `Sources/ThreeAnimation/Tracks/VectorKeyframeTrack.swift` and module `ThreeAnimation`.

