---
title: "BezierInterpolant"
sidebar_label: "BezierInterpolant"
description: "A cubic Bezier interpolant driven by explicit in/out tangent control points."
---

```swift title="Declaration"
public struct BezierInterpolant: Interpolant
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
    _ parameterPositions: [Float],
    _ sampleValues: [Float],
    _ sampleSize: Int,
    _ resultBuffer: [Float]? = nil,
    inTangents: [Float]? = nil,
    outTangents: [Float]? = nil
)
```

## Properties

### parameterPositions

```swift title="Declaration"
public var parameterPositions: [Float]
```

### _cachedIndex

```swift title="Declaration"
public var _cachedIndex: Int
```

### resultBuffer

```swift title="Declaration"
public var resultBuffer: [Float]
```

### sampleValues

```swift title="Declaration"
public var sampleValues: [Float]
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
public var inTangents: [Float]?
```

The incoming tangent control points.

### outTangents

```swift title="Declaration"
public var outTangents: [Float]?
```

The outgoing tangent control points.

## Methods

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

Defined in `Sources/ThreeAnimation/BezierInterpolant.swift` and module `ThreeAnimation`.

