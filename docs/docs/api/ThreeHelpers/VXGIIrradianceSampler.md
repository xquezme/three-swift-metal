---
title: "VXGIIrradianceSampler"
sidebar_label: "VXGIIrradianceSampler"
description: "A world-space diffuse irradiance sampler for a prepared voxel volume."
---

```swift title="Declaration"
public struct VXGIIrradianceSampler
```

A world-space diffuse irradiance sampler for a prepared voxel volume.

```js
const irradiance = vxgiIrradiance( volume, { coneCount: 8 } );
const color = irradiance( position, normal );
```

```swift
let irradiance = vxgiIrradiance(volume, coneCount: 8)
let color = irradiance(position, normal)
```

## Properties

### volume

```swift title="Declaration"
public let volume: VXGIVolume
```

The sampled volume.

### coneCount

```swift title="Declaration"
public let coneCount: Int
```

Number of cones per sample.

## Methods

### callAsFunction

```swift title="Declaration"
public func callAsFunction(
    _ position: Vector3,
    _ normal: Vector3,
    _ sample: CGFloat = 0,
) -> Vector3
```

Samples diffuse irradiance at a world position and normal.

### callAsFunction (2)

```swift title="Declaration"
public func callAsFunction(
    position: Vector3,
    normal: Vector3,
    sample: CGFloat = 0,
) -> Vector3
```

Samples diffuse irradiance at a world position and normal.

### sampleIrradiance

```swift title="Declaration"
public func sampleIrradiance(
    _ position: Vector3,
    _ normal: Vector3,
    _ sample: CGFloat = 0,
    screenCoordinate: Vector2?,
) -> Vector3
```

Samples diffuse irradiance at a world position, normal, and screen coordinate.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

