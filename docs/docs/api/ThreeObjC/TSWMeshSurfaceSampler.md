---
title: "TSWMeshSurfaceSampler"
sidebar_label: "TSWMeshSurfaceSampler"
description: "Public class TSWMeshSurfaceSampler in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMeshSurfaceSampler: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

### init (2)

```swift title="Declaration"
public init(mesh: TSWMesh)
```

## Properties

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry
```

### randomFunction

```swift title="Declaration"
@objc public var randomFunction: () -> CGFloat
```

### indexAttribute

```swift title="Declaration"
@objc public var indexAttribute: TSWBufferAttribute?
```

### positionAttribute

```swift title="Declaration"
@objc public var positionAttribute: TSWBufferAttribute?
```

### normalAttribute

```swift title="Declaration"
@objc public var normalAttribute: TSWBufferAttribute?
```

### colorAttribute

```swift title="Declaration"
@objc public var colorAttribute: TSWBufferAttribute?
```

### uvAttribute

```swift title="Declaration"
@objc public var uvAttribute: TSWBufferAttribute?
```

### weightAttribute

```swift title="Declaration"
@objc public var weightAttribute: TSWBufferAttribute?
```

### hasDistribution

```swift title="Declaration"
@objc public var hasDistribution: Bool
```

### distribution

```swift title="Declaration"
@objc public var distribution: [CGFloat]
```

## Methods

### useWeightAttribute

```swift title="Declaration"
public func useWeightAttribute(_ name: String?) -> TSWMeshSurfaceSampler
```

### build

```swift title="Declaration"
@objc public func build() -> TSWMeshSurfaceSampler
```

### setRandomGenerator

```swift title="Declaration"
public func setRandomGenerator(_ randomFunction: @escaping () -> CGFloat) -> TSWMeshSurfaceSampler
```

### samplePosition

```swift title="Declaration"
public func samplePosition(_ target: TSWVector3) -> TSWMeshSurfaceSampler
```

### samplePosition (2)

```swift title="Declaration"
public func samplePosition(_ target: TSWVector3, normal targetNormal: TSWVector3) -> TSWMeshSurfaceSampler
```

### samplePosition (3)

```swift title="Declaration"
public func samplePosition(
    _ target: TSWVector3,
    normal targetNormal: TSWVector3,
    color targetColor: TSWColor,
) -> TSWMeshSurfaceSampler
```

### samplePosition (4)

```swift title="Declaration"
public func samplePosition(
    _ target: TSWVector3,
    normal targetNormal: TSWVector3,
    color targetColor: TSWColor,
    uv targetUV: TSWVector2,
) -> TSWMeshSurfaceSampler
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

