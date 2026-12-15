---
title: "MeshletBatch"
sidebar_label: "MeshletBatch"
description: "A batch of objects sharing clusters and a material."
---

```swift title="Declaration"
public final class MeshletBatch
```

A batch of objects sharing clusters and a material.

```js
const batch = new MeshletBatch( clusters, material, receiveShadow, capacity, renderer, culling );
```

```swift
let batch = MeshletBatch(clusters: clusters, material: material, capacity: 16)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

Batch configuration parameters.

#### Properties

##### debug

```swift title="Declaration"
public var debug: Bool
```

Whether the clusters are shown instead of the material.

##### lodCount

```swift title="Declaration"
public var lodCount: Int?
```

The number of levels of detail used.

##### depthPrepass

```swift title="Declaration"
public var depthPrepass: Bool
```

Whether depth is drawn before the material.

##### instanced

```swift title="Declaration"
public var instanced: Bool
```

Whether objects are instanced meshes.

##### instanceColor

```swift title="Declaration"
public var instanceColor: Bool
```

Whether instanced meshes have instance colors.

##### queueBudget

```swift title="Declaration"
public var queueBudget: Int
```

The minimum number of work queue items.

##### maxChunks

```swift title="Declaration"
public var maxChunks: Int?
```

The number of chunks of the most detailed level.

## Initializers

### init

```swift title="Declaration"
public init(
    clusters: MeshletGeometryData,
    material: Material,
    receiveShadow: Bool = false,
    capacity: Int = 0,
    renderer: MetalRenderer? = nil,
    culling: MeshletCulling? = nil,
    parameters: Parameters = Parameters(),
)
```

Creates a batch.

## Properties

### clusters

```swift title="Declaration"
public let clusters: MeshletGeometryData
```

The cluster data of the geometry.

### material

```swift title="Declaration"
public let material: Material
```

The material of the objects.

### materialVersion

```swift title="Declaration"
public let materialVersion: Int
```

The material version at creation.

### receiveShadow

```swift title="Declaration"
public let receiveShadow: Bool
```

Whether the objects receive shadows.

### debug

```swift title="Declaration"
public let debug: Bool
```

Whether the clusters are shown instead of the material.

### culling

```swift title="Declaration"
public weak var culling: MeshletCulling?
```

The culling state.

### occlusion

```swift title="Declaration"
public var occlusion: MeshletOcclusion?
```

The occlusion data of the view.

### depthPrepass

```swift title="Declaration"
public let depthPrepass: Bool
```

Whether depth is drawn before the material.

### instanced

```swift title="Declaration"
public private(set) var instanced: Bool
```

Whether objects are instanced meshes.

### instanceColor

```swift title="Declaration"
public private(set) var instanceColor: Bool
```

Whether instanced meshes have instance colors.

### deformed

```swift title="Declaration"
public let deformed: Bool
```

Whether the material deforms positions with a node.

### gpuTransform

```swift title="Declaration"
public let gpuTransform: Bool
```

Whether transforms are evaluated on the GPU in the reference pipeline.

### lodCount

```swift title="Declaration"
public let lodCount: Int
```

The number of levels of detail used.

### queueBudget

```swift title="Declaration"
public let queueBudget: Int
```

The minimum number of work queue items.

### maxChunks

```swift title="Declaration"
public let maxChunks: Int
```

The number of chunks of the most detailed level.

### cone

```swift title="Declaration"
public let cone: Bool
```

Whether the batch uses cluster cone culling.

### added

```swift title="Declaration"
public private(set) var added: Bool
```

Whether the batch was registered with its culling state.

### shadow

```swift title="Declaration"
public var shadow: Bool
```

Whether the batch is a shadow pass batch.

### capacity

```swift title="Declaration"
public private(set) var capacity: Int
```

The maximum number of objects.

### count

```swift title="Declaration"
public var count: Int
```

The number of active objects.

### attributeLayout

```swift title="Declaration"
public let attributeLayout: [String: MeshletAttributeLayout]
```

The cached attribute layouts of the vertex buffer.

### renderer

```swift title="Declaration"
public weak var renderer: MetalRenderer?
```

The renderer used for device access.

### instances

```swift title="Declaration"
public private(set) var instances: [MeshletBatchInstance] = []
```

The compacted object instances.

### vertexBuffer

```swift title="Declaration"
public private(set) var vertexBuffer: (any MTLBuffer)?
```

The cached vertex buffer.

### indexBuffer

```swift title="Declaration"
public private(set) var indexBuffer: (any MTLBuffer)?
```

The cached index buffer.

### chunkBuffer

```swift title="Declaration"
public private(set) var chunkBuffer: (any MTLBuffer)?
```

The cached chunk buffer.

### instanceBuffer

```swift title="Declaration"
public private(set) var instanceBuffer: (any MTLBuffer)?
```

The compacted world matrix buffer.

### previousInstanceBuffer

```swift title="Declaration"
public private(set) var previousInstanceBuffer: (any MTLBuffer)?
```

The previous world matrix buffer.

### computeNodes

```swift title="Declaration"
public var computeNodes: [String] = []
```

The names of compute nodes used by the batch.

## Methods

### update

```swift title="Declaration"
public func update(
    _ objects: [Object3D],
    pipeline: MeshletDrawingPipeline? = nil,
    upload: Bool = true,
    levels: [Int]? = nil,
)
```

Updates and compacts the objects of the batch.

```js
batch.update( objects, pipeline, true );
```

```swift
batch.update([mesh])
```

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the cached buffers and instances.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

