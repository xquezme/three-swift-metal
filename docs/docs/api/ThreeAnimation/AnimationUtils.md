---
title: "AnimationUtils"
sidebar_label: "AnimationUtils"
description: "Utility helpers for animation clips and keyframe tracks."
---

```swift title="Declaration"
public enum AnimationUtils: Sendable
```

Utility helpers for animation clips and keyframe tracks.

```js
const subclip = THREE.AnimationUtils.subclip( clip, 'clip_0_10', 0, 10, 30 );
```

```swift
let subclip = AnimationUtils.subclip(clip, "clip_0_10", 0, 10, 30)
```

## Methods

### convertArray

```swift title="Declaration"
public static func convertArray<Element>(_ array: [Element], to _: [Element].Type) -> [Element]
```

Converts an array to the requested array type.

### hasTangents

```swift title="Declaration"
public static func hasTangents(_ settings: KeyframeTrackSettings?) -> Bool
```

Returns `true` when the settings carry both tangent arrays.

### getKeyframeOrder

```swift title="Declaration"
public static func getKeyframeOrder(_ times: [CGFloat]) -> [Int]
```

Returns the indices that sort keyframe times in ascending order.

### sortedArray

```swift title="Declaration"
public static func sortedArray<T>(_ values: [T], _ stride: Int, _ order: [Int]) -> [T]
```

Sorts the given flat value array using a previously computed order.

### flattenJSON

```swift title="Declaration"
public static func flattenJSON(
    _ jsonKeys: [[String: Any]],
    _ times: inout [CGFloat],
    _ values: inout [CGFloat],
    _ valuePropertyName: String,
)
```

Flattens array-of-structures keyframe data into times and values.

### arraySlice

```swift title="Declaration"
public static func arraySlice<T>(_ array: [T], _ from: Int, _ to: Int) -> [T]
```

Returns a slice of the array, following JavaScript `Array#slice` bounds.

### subclip

```swift title="Declaration"
public static func subclip(
    _ sourceClip: AnimationClip,
    _ name: String,
    _ startFrame: CGFloat,
    _ endFrame: CGFloat,
    _ fps: CGFloat = 30,
) -> AnimationClip
```

Creates a new clip containing only the segment between the given frames.

### makeClipAdditive

```swift title="Declaration"
public static func makeClipAdditive(
    _ targetClip: AnimationClip,
    _ referenceFrame: CGFloat = 0,
    _ referenceClip: AnimationClip? = nil,
    _ fps: CGFloat = 30,
) -> AnimationClip
```

Converts the keyframes of a clip to an additive format.

Defined in `Sources/ThreeAnimation/Core/AnimationUtils.swift` and module `ThreeAnimation`.

