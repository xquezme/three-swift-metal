---
title: "KeyframeTrackSettings"
sidebar_label: "KeyframeTrackSettings"
description: "Tangent settings for Bezier keyframe tracks."
---

```swift title="Declaration"
public struct KeyframeTrackSettings: Sendable, Equatable, Hashable
```

Tangent settings for Bezier keyframe tracks.

```js
track.settings = {
  inTangents: new Float32Array( [ 0, 0, 1, 1 ] ),
  outTangents: new Float32Array( [ 0.5, 0, 1.5, 1 ] )
};
```

```swift
track.settings = KeyframeTrackSettings(
    inTangents: [0, 0, 1, 1],
    outTangents: [0.5, 0, 1.5, 1]
)
```

## Initializers

### init

```swift title="Declaration"
public init(inTangents: [Float]? = nil, outTangents: [Float]? = nil)
```

## Properties

### inTangents

```swift title="Declaration"
public var inTangents: [Float]?
```

The incoming tangent control points stored as `[time, value]` pairs.

### outTangents

```swift title="Declaration"
public var outTangents: [Float]?
```

The outgoing tangent control points stored as `[time, value]` pairs.

Defined in `Sources/ThreeAnimation/KeyframeTrackSettings.swift` and module `ThreeAnimation`.

