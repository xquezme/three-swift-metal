---
title: "BezierInterpolant"
sidebar_label: "BezierInterpolant"
description: "A cubic Bezier interpolant driven by explicit in/out tangent control points."
---

```swift title="Declaration"
public struct BezierInterpolant: Interpolant, Sendable
```

A cubic Bezier interpolant driven by explicit in/out tangent control points.

Tangent arrays store `[time, value]` pairs per keyframe and component.

```js
const interpolant = new THREE.BezierInterpolant( [ 0, 1 ], [ 0, 1 ], 1 );
```

```swift
var interpolant = BezierInterpolant([0, 1], [0, 1], 1)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ parameterPositions: [CGFloat],
    _ sampleValues: [CGFloat],
    _ sampleSize: Int,
    _ resultBuffer: [CGFloat]? = nil,
    inTangents: [CGFloat]? = nil,
    outTangents: [CGFloat]? = nil,
)
```

## Properties

### parameterPositions

```swift title="Declaration"
public var parameterPositions: [CGFloat]
```

### _cachedIndex

```swift title="Declaration"
public var _cachedIndex: Int
```

### resultBuffer

```swift title="Declaration"
public var resultBuffer: [CGFloat]
```

### sampleValues

```swift title="Declaration"
public var sampleValues: [CGFloat]
```

### valueSize

```swift title="Declaration"
public var valueSize: Int
```

### settings

```swift title="Declaration"
public var settings: InterpolantSettings?
```

### inTangents

```swift title="Declaration"
public var inTangents: [CGFloat]?
```

The incoming tangent control points.

### outTangents

```swift title="Declaration"
public var outTangents: [CGFloat]?
```

The outgoing tangent control points.

## Methods

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat]
```

Defined in `Sources/ThreeAnimation/Tracks/BezierInterpolant.swift` and module `ThreeAnimation`.

