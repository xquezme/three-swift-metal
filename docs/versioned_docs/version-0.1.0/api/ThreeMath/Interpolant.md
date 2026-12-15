---
title: "Interpolant"
sidebar_label: "Interpolant"
description: "An interpolant over parametric samples."
---

```swift title="Declaration"
public protocol Interpolant: Sendable, Equatable, Hashable
```

An interpolant over parametric samples.

```js
const interpolant = new THREE.LinearInterpolant( [ 0, 1 ], [ 0, 0, 1, 1 ], 2 );
const result = interpolant.evaluate( 0.5 );
```

```swift
var interpolant = LinearInterpolant([0, 1], [0, 0, 1, 1], 2)
let result = interpolant.evaluate(0.5)
```

## Properties

### parameterPositions

```swift title="Declaration"
var parameterPositions: [Float]
```

### _cachedIndex

```swift title="Declaration"
var _cachedIndex: Int
```

### resultBuffer

```swift title="Declaration"
var resultBuffer: [Float]
```

### sampleValues

```swift title="Declaration"
var sampleValues: [Float]
```

### valueSize

```swift title="Declaration"
var valueSize: Int
```

### settings

```swift title="Declaration"
var settings: InterpolantSettings?
```

### DefaultSettings_

```swift title="Declaration"
var DefaultSettings_: InterpolantSettings
```

### DefaultSettings_ (2)

```swift title="Declaration"
var DefaultSettings_: InterpolantSettings
```

## Methods

### evaluate

```swift title="Declaration"
mutating func evaluate(_ t: Float) -> [Float]
```

### getSettings_

```swift title="Declaration"
func getSettings_() -> InterpolantSettings
```

### copySampleValue_

```swift title="Declaration"
mutating func copySampleValue_(_ index: Int) -> [Float]
```

### interpolate_

```swift title="Declaration"
mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

### intervalChanged_

```swift title="Declaration"
mutating func intervalChanged_(_ i1: Int, _ t0: Float, _ t1: Float)
```

### getSettings_ (2)

```swift title="Declaration"
func getSettings_() -> InterpolantSettings
```

### copySampleValue_ (2)

```swift title="Declaration"
mutating func copySampleValue_(_ index: Int) -> [Float]
```

### intervalChanged_ (2)

```swift title="Declaration"
mutating func intervalChanged_(_ i1: Int, _ t0: Float, _ t1: Float)
```

### interpolate_ (2)

```swift title="Declaration"
mutating func interpolate_(_ i1: Int, _ t0: Float, _ t: Float, _ t1: Float) -> [Float]
```

### evaluate (2)

```swift title="Declaration"
mutating func evaluate(_ t: Float) -> [Float]
```

Defined in `Sources/ThreeMath/Interpolant.swift` and module `ThreeMath`.

