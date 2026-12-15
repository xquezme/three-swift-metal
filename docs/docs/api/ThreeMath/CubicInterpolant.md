---
title: "CubicInterpolant"
sidebar_label: "CubicInterpolant"
description: "A cubic spline interpolant with linear-slope Hermite tangents."
---

```swift title="Declaration"
public struct CubicInterpolant: Interpolant, Sendable
```

A cubic spline interpolant with linear-slope Hermite tangents.

```js
const interpolant = new THREE.CubicInterpolant( [ 0, 1, 2 ], [ 0, 1, 2 ], 1 );
const result = interpolant.evaluate( 0.5 );
```

```swift
var interpolant = CubicInterpolant([0, 1, 2], [0, 1, 2], 1)
let result = interpolant.evaluate(0.5)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ parameterPositions: [CGFloat],
    _ sampleValues: [CGFloat],
    _ sampleSize: Int,
    _ resultBuffer: [CGFloat]? = nil,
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

## Methods

### intervalChanged_

```swift title="Declaration"
public mutating func intervalChanged_(_ i1: Int, _ t0: CGFloat, _ t1: CGFloat)
```

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat]
```

Defined in `Sources/ThreeMath/Interpolants/CubicInterpolant.swift` and module `ThreeMath`.

