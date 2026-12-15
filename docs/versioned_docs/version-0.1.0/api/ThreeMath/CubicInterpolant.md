---
title: "CubicInterpolant"
sidebar_label: "CubicInterpolant"
description: "A cubic spline interpolant with linear-slope Hermite tangents."
---

```swift title="Declaration"
public struct CubicInterpolant: Interpolant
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
    _ parameterPositions: [Float],
    _ sampleValues: [Float],
    _ sampleSize: Int,
    _ resultBuffer: [Float]? = nil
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

## Methods

### intervalChanged_

```swift title="Declaration"
public mutating func intervalChanged_(_ i1: Int, _ t0: Float, _ t1: Float)
```

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

Defined in `Sources/ThreeMath/CubicInterpolant.swift` and module `ThreeMath`.

