---
title: "StringKeyframeTrack"
sidebar_label: "StringKeyframeTrack"
description: "A track for string keyframe values."
---

```swift title="Declaration"
public final class StringKeyframeTrack: KeyframeTrack
```

A track for string keyframe values.

```js
const track = new THREE.StringKeyframeTrack( '.name', [ 0, 1 ], [ 'foo', 'bar' ] );
```

```swift
let track = StringKeyframeTrack(".name", [0, 1], ["foo", "bar"])
```

## Initializers

### init

```swift title="Declaration"
public init(_ name: String, _ times: [CGFloat], _ values: [String])
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### values

```swift title="Declaration"
public var values: [String]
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

Defined in `Sources/ThreeAnimation/Tracks/StringKeyframeTrack.swift` and module `ThreeAnimation`.

