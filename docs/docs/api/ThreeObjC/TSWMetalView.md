---
title: "TSWMetalView"
sidebar_label: "TSWMetalView"
description: "Public class TSWMetalView in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalView: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(scene: TSWScene?, camera: TSWObject3D?)
```

### init (3)

```swift title="Declaration"
public init(
    scene: TSWScene?,
    camera: TSWObject3D?,
    antialias: Bool,
    lifecycle: TSWMetalAppLifecycle?,
    onHostReady: ((AnyObject) -> Void)?,
    onFrame: ((Double) -> Void)?,
    onDisplayTraitsChange: ((TSWMetalDisplayTraits) -> Void)?,
    onMemoryWarning: (() -> Void)?,
    onDisplayConfigurationChange: (() -> Void)?,
    onReduceMotionChange: ((Bool) -> Void)?,
    onError: ((NSError) -> Void)?,
)
```

## Properties

### scene

```swift title="Declaration"
@objc public let scene: TSWScene?
```

### camera

```swift title="Declaration"
@objc public let camera: TSWObject3D?
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

