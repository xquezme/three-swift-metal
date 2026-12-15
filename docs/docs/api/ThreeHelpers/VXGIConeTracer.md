---
title: "VXGIConeTracer"
sidebar_label: "VXGIConeTracer"
description: "Traces a cone through a voxel volume."
---

```swift title="Declaration"
public struct VXGIConeTracer
```

Traces a cone through a voxel volume.

```js
const trace = createConeTracer( volume, { radianceNode: volume.radianceNode } );
const cone = trace( origin, direction, tanHalfAngle, maxDistance );
```

```swift
let trace = createConeTracer(volume, options: VXGIConeTracerOptions(radianceNode: volume.radianceNode))
let cone = trace(origin, direction, tanHalfAngle, maxDistance)
```

## Properties

### volume

```swift title="Declaration"
public let volume: VXGIVolume
```

The volume.

### maxSteps

```swift title="Declaration"
public let maxSteps: Int
```

Maximum number of steps per cone.

## Methods

### callAsFunction

```swift title="Declaration"
public func callAsFunction(
    _ origin: Vector3,
    _ direction: Vector3,
    _ tanHalfAngle: CGFloat,
    _ maxDistance: CGFloat,
    _ aoDistance: CGFloat? = nil,
) -> VXGIConeSample
```

Traces a cone and returns the gathered radiance, occlusion, and AO.

### callAsFunction (2)

```swift title="Declaration"
public func callAsFunction(
    origin: Vector3,
    direction: Vector3,
    tanHalfAngle: CGFloat,
    maxDistance: CGFloat,
    aoDistance: CGFloat? = nil,
) -> VXGIConeSample
```

Traces a cone and returns the gathered radiance, occlusion, and AO.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

