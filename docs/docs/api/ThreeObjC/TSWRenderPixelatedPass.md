---
title: "TSWRenderPixelatedPass"
sidebar_label: "TSWRenderPixelatedPass"
description: "Public class TSWRenderPixelatedPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRenderPixelatedPass: TSWPass
```

## Initializers

### init

```swift title="Declaration"
public init(
    pixelSize: CGFloat,
    scene: TSWScene,
    camera: TSWObject3D,
    normalEdgeStrength: CGFloat,
    depthEdgeStrength: CGFloat,
)
```

### init (2)

```swift title="Declaration"
public convenience init(pixelSize: CGFloat, scene: TSWScene, camera: TSWObject3D)
```

## Properties

### pixelSize

```swift title="Declaration"
@objc public var pixelSize: CGFloat
```

### scene

```swift title="Declaration"
@objc public var scene: TSWScene
```

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera
```

### normalEdgeStrength

```swift title="Declaration"
@objc public var normalEdgeStrength: CGFloat
```

### depthEdgeStrength

```swift title="Declaration"
@objc public var depthEdgeStrength: CGFloat
```

### renderPass

```swift title="Declaration"
@objc public var renderPass: TSWPass
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

