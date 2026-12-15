---
title: "TSWMeshletCluster"
sidebar_label: "TSWMeshletCluster"
description: "Public class TSWMeshletCluster in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletCluster: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    triangleStart: Int,
    triangleCount: Int,
    vertexIndices: [UInt32],
    center: TSWVector3,
    radius: CGFloat,
    coneAxis: TSWVector3,
    coneCutoff: CGFloat,
    backfaceRatio: CGFloat,
)
```

## Properties

### triangleStart

```swift title="Declaration"
@objc public var triangleStart: Int
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

### vertexIndices

```swift title="Declaration"
@objc public var vertexIndices: [UInt32]
```

### center

```swift title="Declaration"
@objc public var center: TSWVector3
```

### radius

```swift title="Declaration"
@objc public var radius: CGFloat
```

### coneAxis

```swift title="Declaration"
@objc public var coneAxis: TSWVector3
```

### coneCutoff

```swift title="Declaration"
@objc public var coneCutoff: CGFloat
```

### backfaceRatio

```swift title="Declaration"
@objc public var backfaceRatio: CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

