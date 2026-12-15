---
title: "ImprovedNoise"
sidebar_label: "ImprovedNoise"
description: "Perlin improved noise generator matching the Three.js ImprovedNoise addon."
---

```swift title="Declaration"
public struct ImprovedNoise: Sendable
```

Perlin improved noise generator matching the Three.js `ImprovedNoise` addon.

```js
const perlin = new ImprovedNoise();
const value = perlin.noise( 1, 2, 3 );
```

```swift
let perlin = ImprovedNoise()
let value = perlin.noise(1, 2, 3)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### noise

```swift title="Declaration"
public func noise(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat
```

Returns the noise value at the given point.

Defined in `Sources/ThreeMath/Noise/ImprovedNoise.swift` and module `ThreeMath`.

