---
title: "TSWMeshletBatch"
sidebar_label: "TSWMeshletBatch"
description: "Public class TSWMeshletBatch in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletBatch: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithClusters:material:receiveShadow:capacity:culling:) public init(
    clusters: TSWMeshletGeometryData,
    material: TSWMaterial,
    receiveShadow: Bool,
    capacity: Int,
    culling: TSWMeshletCulling?,
)
```

## Properties

### clusters

```swift title="Declaration"
@objc public var clusters: TSWMeshletGeometryData
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

### materialVersion

```swift title="Declaration"
@objc public var materialVersion: Int
```

### receiveShadow

```swift title="Declaration"
@objc public var receiveShadow: Bool
```

### debug

```swift title="Declaration"
@objc public var debug: Bool
```

### culling

```swift title="Declaration"
@objc public var culling: TSWMeshletCulling?
```

### occlusion

```swift title="Declaration"
@objc public var occlusion: TSWMeshletOcclusion?
```

### depthPrepass

```swift title="Declaration"
@objc public var depthPrepass: Bool
```

### instanced

```swift title="Declaration"
@objc public var instanced: Bool
```

### instanceColor

```swift title="Declaration"
@objc public var instanceColor: Bool
```

### deformed

```swift title="Declaration"
@objc public var deformed: Bool
```

### gpuTransform

```swift title="Declaration"
@objc public var gpuTransform: Bool
```

### lodCount

```swift title="Declaration"
@objc public var lodCount: Int
```

### queueBudget

```swift title="Declaration"
@objc public var queueBudget: Int
```

### maxChunks

```swift title="Declaration"
@objc public var maxChunks: Int
```

### cone

```swift title="Declaration"
@objc public var cone: Bool
```

### added

```swift title="Declaration"
@objc public var added: Bool
```

### shadow

```swift title="Declaration"
@objc public var shadow: Bool
```

### capacity

```swift title="Declaration"
@objc public var capacity: Int
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### instances

```swift title="Declaration"
@objc public var instances: [TSWMeshletBatchInstance]
```

### computeNodes

```swift title="Declaration"
@objc public var computeNodes: [String]
```

## Methods

### update

```swift title="Declaration"
@objc(update:pipeline:upload:levels:) public func update(
    _ objects: [TSWObject3D],
    pipeline: TSWMeshletDrawingPipeline?,
    upload: Bool,
    levels: [Int]?,
)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

