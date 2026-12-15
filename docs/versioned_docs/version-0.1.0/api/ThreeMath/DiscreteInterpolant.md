---
title: "DiscreteInterpolant"
sidebar_label: "DiscreteInterpolant"
description: "An interpolant that evaluates to the sample value preceding the parameter."
---

```swift title="Declaration"
public struct DiscreteInterpolant: Interpolant
```

An interpolant that evaluates to the sample value preceding the parameter.

```js
const interpolant = new THREE.DiscreteInterpolant( [ 0, 1, 2 ], [ 1, 11, 2, 22, 3, 33 ], 2 );
const result = interpolant.evaluate( 1.5 );
```

```swift
var interpolant = DiscreteInterpolant([0, 1, 2], [1, 11, 2, 22, 3, 33], 2)
let result = interpolant.evaluate(1.5)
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

Defined in `Sources/ThreeMath/DiscreteInterpolant.swift` and module `ThreeMath`.

