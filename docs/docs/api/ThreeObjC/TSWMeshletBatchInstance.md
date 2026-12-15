---
title: "TSWMeshletBatchInstance"
sidebar_label: "TSWMeshletBatchInstance"
description: "Public class TSWMeshletBatchInstance in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletBatchInstance: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    objectID: Int,
    instanceIndex: Int,
    matrixWorld: TSWMatrix4,
    previousMatrixWorld: TSWMatrix4,
    instanceColor: TSWColor?,
    frustumCulled: Bool,
    requestedLevel: NSNumber?,
)
```

## Properties

### objectID

```swift title="Declaration"
@objc public var objectID: Int
```

### instanceIndex

```swift title="Declaration"
@objc public var instanceIndex: Int
```

### matrixWorld

```swift title="Declaration"
@objc public var matrixWorld: TSWMatrix4
```

### previousMatrixWorld

```swift title="Declaration"
@objc public var previousMatrixWorld: TSWMatrix4
```

### instanceColor

```swift title="Declaration"
@objc public var instanceColor: TSWColor?
```

### frustumCulled

```swift title="Declaration"
@objc public var frustumCulled: Bool
```

### requestedLevel

```swift title="Declaration"
@objc public var requestedLevel: NSNumber?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

