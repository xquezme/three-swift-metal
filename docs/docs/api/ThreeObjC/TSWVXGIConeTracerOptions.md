---
title: "TSWVXGIConeTracerOptions"
sidebar_label: "TSWVXGIConeTracerOptions"
description: "Public class TSWVXGIConeTracerOptions in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGIConeTracerOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithRadianceNode:directionalNode:maxSteps:) public init(
    radianceNode: TSWVXGITexture3D?,
    directionalNode: TSWVXGITexture3D?,
    maxSteps: Int,
)
```

## Properties

### radianceNode

```swift title="Declaration"
@objc public var radianceNode: TSWVXGITexture3D?
```

### directionalNode

```swift title="Declaration"
@objc public var directionalNode: TSWVXGITexture3D?
```

### maxSteps

```swift title="Declaration"
@objc public var maxSteps: Int
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

