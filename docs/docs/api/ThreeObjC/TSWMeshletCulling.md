---
title: "TSWMeshletCulling"
sidebar_label: "TSWMeshletCulling"
description: "Public class TSWMeshletCulling in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletCulling: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCapacity:shadow:occlusion:) public init(
    capacity: TSWMeshletCullingCapacity,
    shadow: Bool,
    occlusion: TSWMeshletOcclusion?,
)
```

## Properties

### capacity

```swift title="Declaration"
@objc public var capacity: TSWMeshletCullingCapacity
```

### shadow

```swift title="Declaration"
@objc public var shadow: Bool
```

### occlusion

```swift title="Declaration"
@objc public var occlusion: TSWMeshletOcclusion?
```

### batches

```swift title="Declaration"
@objc public var batches: [TSWMeshletBatch]
```

## Methods

### add

```swift title="Declaration"
@objc(add:) public func add(_ batch: TSWMeshletBatch) -> Bool
```

### remove

```swift title="Declaration"
@objc(remove:) public func remove(_ batch: TSWMeshletBatch)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

