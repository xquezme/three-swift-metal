---
title: "KeyframeTrack"
sidebar_label: "KeyframeTrack"
description: "A timed sequence of keyframes that animates a property of an object."
---

```swift title="Declaration"
open class KeyframeTrack
```

A timed sequence of keyframes that animates a property of an object.

```js
const track = new THREE.KeyframeTrack( '.rotation[x]', [ 0, 1 ], [ 0, 360 ] );
```

```swift
let track = KeyframeTrack(".rotation[x]", [0, 1], [0, 360])
```

## Nested Types

### var

```swift title="Declaration"
public class var DefaultInterpolation: InterpolationMode
```

The default interpolation mode of this track.

### var

```swift title="Declaration"
open class var supportedInterpolations: [InterpolationMode]
```

Interpolation modes supported by this track type.

## Initializers

### init

```swift title="Declaration"
public init(
    _ name: String,
    _ times: [CGFloat],
    _ values: [CGFloat],
    _ interpolation: InterpolationMode? = nil,
)
```

Creates a keyframe track with numeric values.

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### name

```swift title="Declaration"
public var name: String
```

The track name, an object path understood by `PropertyBinding`.

### times

```swift title="Declaration"
public var times: [CGFloat]
```

The keyframe times in seconds.

### settings

```swift title="Declaration"
public var settings: KeyframeTrackSettings?
```

The keyframe values.

### ValueTypeName

```swift title="Declaration"
open var ValueTypeName: String
```

The value type name, matching Three.js `ValueTypeName`.

### valueTypeName

```swift title="Declaration"
public var valueTypeName: String
```

Swift-style accessor for `ValueTypeName`.

### isCubicSplineTrack

```swift title="Declaration"
open var isCubicSplineTrack: Bool
```

Whether this track stores GLTF cubic spline values with tangents.

### defaultInterpolation

```swift title="Declaration"
public var defaultInterpolation: InterpolationMode
```

Instance accessor for the default interpolation mode.

### DefaultInterpolation

```swift title="Declaration"
public var DefaultInterpolation: InterpolationMode
```

Instance accessor for `DefaultInterpolation`.

## Methods

### toJSON

```swift title="Declaration"
public static func toJSON(_ track: KeyframeTrack) -> [String: Any]
```

Serializes the given track into a JSON-compatible dictionary.

### toJSON (2)

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes this track into a JSON-compatible dictionary.

### createInterpolant

```swift title="Declaration"
open func createInterpolant(_ result: [CGFloat]? = nil) -> any Interpolant
```

Creates a discrete interpolant for this track.

### setInterpolation

```swift title="Declaration"
public func setInterpolation(_ interpolation: InterpolationMode) -> Self
```

Defines the interpolation mode for this track.

### getInterpolation

```swift title="Declaration"
public func getInterpolation() -> InterpolationMode
```

Returns the current interpolation mode.

### getValueSize

```swift title="Declaration"
public func getValueSize() -> Int
```

Returns the number of values per keyframe.

### shift

```swift title="Declaration"
public func shift(_ timeOffset: CGFloat) -> Self
```

Moves all keyframes by the given time offset.

### scale

```swift title="Declaration"
public func scale(_ timeScale: CGFloat) -> Self
```

Scales all keyframe times by the given factor.

### trim

```swift title="Declaration"
public func trim(_ startTime: CGFloat, _ endTime: CGFloat) -> Self
```

Removes keyframes outside the given time range.

### validate

```swift title="Declaration"
public func validate() -> Bool
```

Returns `true` when the keyframe values and times are valid.

### optimize

```swift title="Declaration"
public func optimize() -> Self
```

Removes redundant sequential keyframes.

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new track with copied values from this instance.

Defined in `Sources/ThreeAnimation/Tracks/KeyframeTrack.swift` and module `ThreeAnimation`.

