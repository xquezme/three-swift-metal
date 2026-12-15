---
title: "QuaternionLinearInterpolant"
sidebar_label: "QuaternionLinearInterpolant"
description: "A spherical linear quaternion interpolant."
---

```swift title="Declaration"
public struct QuaternionLinearInterpolant: Interpolant, Sendable
```

A spherical linear quaternion interpolant.

```js
const interpolant = new THREE.QuaternionLinearInterpolant(
  [ 0, 1 ],
  [ 0, 0, 0, 1, 0, 0, 1, 0 ],
  4
);
const result = interpolant.evaluate( 0.5 );
```

```swift
var interpolant = QuaternionLinearInterpolant([0, 1], [0, 0, 0, 1, 0, 0, 1, 0], 4)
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

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat]
```

Defined in `Sources/ThreeMath/Interpolants/QuaternionLinearInterpolant.swift` and module `ThreeMath`.

