---
title: "MeshletDrawingPipeline"
sidebar_label: "MeshletDrawingPipeline"
description: "A drawing pipeline that clusters meshes into meshlets, culls them, and draws them."
---

```swift title="Declaration"
open class MeshletDrawingPipeline
```

A drawing pipeline that clusters meshes into meshlets, culls them, and draws them.

```js
renderer.drawingPipeline = new MeshletDrawingPipeline( { lodThreshold: 1, debug: true } );
```

```swift
let pipeline = MeshletDrawingPipeline(lodThreshold: 1, debug: true)
let result = try pipeline.render(scene: scene, camera: camera, width: 128, height: 128)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

Pipeline configuration parameters.

#### Properties

##### lodThreshold

```swift title="Declaration"
public var lodThreshold: CGFloat
```

The projected error in pixels below which a simpler level of detail is selected.

##### shadowLodThreshold

```swift title="Declaration"
public var shadowLodThreshold: CGFloat
```

The projected error in shadow texels below which a simpler level is selected.

##### minScreenRadius

```swift title="Declaration"
public var minScreenRadius: CGFloat
```

The radius in pixels below which objects are not drawn.

##### coarseScreenRadius

```swift title="Declaration"
public var coarseScreenRadius: CGFloat
```

The radius in pixels below which objects use their simplest level.

##### debug

```swift title="Declaration"
public var debug: Bool
```

Whether clusters are shown with a flat color each.

##### occlusionCulling

```swift title="Declaration"
public var occlusionCulling: Bool
```

Whether hidden clusters are occlusion culled.

##### depthPrepass

```swift title="Declaration"
public var depthPrepass: Bool
```

Whether depth is drawn before the material.

## Initializers

### init

```swift title="Declaration"
public init(
    lodThreshold: CGFloat = 1,
    shadowLodThreshold: CGFloat = 1,
    minScreenRadius: CGFloat = 0,
    coarseScreenRadius: CGFloat = 0,
    debug: Bool = false,
    occlusionCulling: Bool = true,
    depthPrepass: Bool = false,
)
```

Creates a meshlet drawing pipeline.

### init (2)

```swift title="Declaration"
public convenience init(parameters: Parameters)
```

Creates a meshlet drawing pipeline from parameters.

## Properties

### MAX_INSTANCES

```swift title="Declaration"
public static let MAX_INSTANCES = 1 << 24
```

The maximum number of objects in one render list.

### DEFAULT_MAX_BINDING_SIZE

```swift title="Declaration"
public static let DEFAULT_MAX_BINDING_SIZE = 134_217_728
```

The default maximum storage buffer binding size.

### BATCH_GROWTH

```swift title="Declaration"
public static let BATCH_GROWTH: CGFloat = 1.25
```

The growth factor of a resized batch capacity.

### QUEUE_ITEMS_PER_OBJECT

```swift title="Declaration"
public static let QUEUE_ITEMS_PER_OBJECT = 4
```

The work items per object of a work queue.

### QUEUE_MIN_OBJECTS

```swift title="Declaration"
public static let QUEUE_MIN_OBJECTS = 64
```

The minimum number of work items of a work queue.

### MAX_WORK_ITEMS

```swift title="Declaration"
public static let MAX_WORK_ITEMS = 1 << 20
```

The maximum number of work items of a work queue.

### isMeshletDrawingPipeline

```swift title="Declaration"
public let isMeshletDrawingPipeline = true
```

Whether this pipeline is a meshlet drawing pipeline.

### lodThreshold

```swift title="Declaration"
public var lodThreshold: CGFloat
```

The projected error in pixels below which a simpler level is selected.

### shadowLodThreshold

```swift title="Declaration"
public var shadowLodThreshold: CGFloat
```

The projected error in shadow texels below which a simpler level is selected.

### minScreenRadius

```swift title="Declaration"
public var minScreenRadius: CGFloat
```

The radius in pixels below which objects are not drawn.

### coarseScreenRadius

```swift title="Declaration"
public var coarseScreenRadius: CGFloat
```

The radius in pixels below which objects use their simplest level.

### debug

```swift title="Declaration"
public var debug: Bool
```

Whether clusters are shown with a flat color each.

### occlusionCulling

```swift title="Declaration"
public var occlusionCulling: Bool
```

Whether hidden clusters are occlusion culled.

### depthPrepass

```swift title="Declaration"
public var depthPrepass: Bool
```

Whether depth is drawn before the material.

### info

```swift title="Declaration"
public var info = MeshletPipelineInfo()
```

The drawn cluster and triangle counters.

### renderer

```swift title="Declaration"
public weak var renderer: MetalRenderer?
```

The renderer that owns the canvas and device.

### maxInstances

```swift title="Declaration"
open var maxInstances: Int
```

The maximum number of objects drawn by the pipeline per render list.

## Methods

### getClusters

```swift title="Declaration"
public func getClusters(
    for geometry: BufferGeometry,
    group: GeometryGroup? = nil,
    prepare: Bool = false,
) throws -> MeshletGeometryData
```

Returns the cluster data of a geometry, creating it on first use.

### prepareAsync

```swift title="Declaration"
public func prepareAsync(scene: Object3D, camera: Camera? = nil) async
```

Prepares the meshlets and levels of detail of a scene.

```js
await pipeline.prepareAsync( scene, camera );
```

```swift
await pipeline.prepareAsync(scene: scene, camera: camera)
```

### render

```swift title="Declaration"
open func render(
    scene: Object3D,
    camera: Camera,
    width: Int,
    height: Int,
    clearColor: Color = Color(0, 0, 0),
) throws -> MeshletRenderResult
```

Renders a scene into CPU-readable color and depth buffers.

```js
renderer.drawingPipeline = new MeshletDrawingPipeline();
renderer.render( scene, camera );
```

```swift
let result = try pipeline.render(scene: scene, camera: camera, width: 128, height: 128)
```

### dispose

```swift title="Declaration"
open func dispose()
```

Releases cached clusters, batches, and GPU resources.

### getQueueCapacity

```swift title="Declaration"
public static func getQueueCapacity(objects: Int, maxChunks: Int, budget: Int = 0) -> Int
```

Number of work items for a batch queue.

### isSupportedObject

```swift title="Declaration"
public static func isSupportedObject(
    _ object: Object3D,
    geometry: BufferGeometry? = nil,
    group: GeometryGroup? = nil,
    allowEmpty: Bool = false,
) -> Bool
```

Returns whether an object can be drawn by the pipeline.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

