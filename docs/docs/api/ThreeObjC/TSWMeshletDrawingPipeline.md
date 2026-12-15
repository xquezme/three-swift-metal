---
title: "TSWMeshletDrawingPipeline"
sidebar_label: "TSWMeshletDrawingPipeline"
description: "Public class TSWMeshletDrawingPipeline in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletDrawingPipeline: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### MAX_INSTANCES

```swift title="Declaration"
@objc public static var MAX_INSTANCES: Int
```

### DEFAULT_MAX_BINDING_SIZE

```swift title="Declaration"
@objc public static var DEFAULT_MAX_BINDING_SIZE: Int
```

### BATCH_GROWTH

```swift title="Declaration"
@objc public static var BATCH_GROWTH: CGFloat
```

### QUEUE_ITEMS_PER_OBJECT

```swift title="Declaration"
@objc public static var QUEUE_ITEMS_PER_OBJECT: Int
```

### QUEUE_MIN_OBJECTS

```swift title="Declaration"
@objc public static var QUEUE_MIN_OBJECTS: Int
```

### MAX_WORK_ITEMS

```swift title="Declaration"
@objc public static var MAX_WORK_ITEMS: Int
```

### isMeshletDrawingPipeline

```swift title="Declaration"
@objc public var isMeshletDrawingPipeline: Bool
```

### lodThreshold

```swift title="Declaration"
@objc public var lodThreshold: CGFloat
```

### shadowLodThreshold

```swift title="Declaration"
@objc public var shadowLodThreshold: CGFloat
```

### minScreenRadius

```swift title="Declaration"
@objc public var minScreenRadius: CGFloat
```

### coarseScreenRadius

```swift title="Declaration"
@objc public var coarseScreenRadius: CGFloat
```

### debug

```swift title="Declaration"
@objc public var debug: Bool
```

### occlusionCulling

```swift title="Declaration"
@objc public var occlusionCulling: Bool
```

### depthPrepass

```swift title="Declaration"
@objc public var depthPrepass: Bool
```

### info

```swift title="Declaration"
@objc public var info: TSWMeshletPipelineInfo
```

### maxInstances

```swift title="Declaration"
@objc public var maxInstances: Int
```

## Methods

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

### getQueueCapacity

```swift title="Declaration"
@objc(getQueueCapacityObjects:maxChunks:budget:) public static func getQueueCapacity(
    objects: Int,
    maxChunks: Int,
    budget: Int,
) -> Int
```

### isSupportedObject

```swift title="Declaration"
@objc(isSupportedObject:geometry:group:allowEmpty:) public static func isSupportedObject(
    _ object: TSWObject3D,
    geometry: TSWGeometry?,
    group: TSWGeometryGroup?,
    allowEmpty: Bool,
) -> Bool
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

