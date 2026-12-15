---
title: "LinearInterpolant"
sidebar_label: "LinearInterpolant"
description: "A basic linear interpolant."
---

```swift title="Declaration"
public struct LinearInterpolant: Interpolant
```

A basic linear interpolant.

```js
const interpolant = new THREE.LinearInterpolant( [ 0, 1 ], [ 0, 0, 1, 1 ], 2 );
const result = interpolant.evaluate( 0.5 );
```

```swift
var interpolant = LinearInterpolant([0, 1], [0, 0, 1, 1], 2)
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

### interpolate_

```swift title="Declaration"
public mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

Defined in `Sources/ThreeMath/LinearInterpolant.swift` and module `ThreeMath`.

