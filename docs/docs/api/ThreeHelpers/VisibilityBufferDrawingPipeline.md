---
title: "VisibilityBufferDrawingPipeline"
sidebar_label: "VisibilityBufferDrawingPipeline"
description: "A meshlet drawing pipeline with a hybrid visibility-buffer rasterizer."
---

```swift title="Declaration"
public final class VisibilityBufferDrawingPipeline: MeshletDrawingPipeline
```

A meshlet drawing pipeline with a hybrid visibility-buffer rasterizer.

```js
renderer.drawingPipeline = new VisibilityBufferDrawingPipeline();
```

```swift
let pipeline = VisibilityBufferDrawingPipeline(maxRasterSize: 16)
let rendered = try pipeline.renderVisibility(scene: scene, camera: camera, width: 128, height: 128)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

Visibility pipeline configuration parameters.

#### Properties

##### lodThreshold

```swift title="Declaration"
public var lodThreshold: CGFloat
```

The projected error in pixels below which a simpler level is selected.

##### shadowLodThreshold

```swift title="Declaration"
public var shadowLodThreshold: CGFloat
```

The projected error in shadow texels below which a simpler level is selected.

##### maxRasterSize

```swift title="Declaration"
public var maxRasterSize: Int
```

The maximum screen-space size in pixels of software rasterized triangles.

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

## Initializers

### init

```swift title="Declaration"
public init(
    lodThreshold: CGFloat = 1,
    shadowLodThreshold: CGFloat = 1,
    maxRasterSize: Int = 8,
    debug: Bool = false,
    occlusionCulling: Bool = true,
)
```

Creates a visibility-buffer drawing pipeline.

### init (2)

```swift title="Declaration"
public convenience init(parameters: Parameters)
```

Creates a visibility-buffer drawing pipeline from parameters.

## Properties

### MAX_TRIANGLES

```swift title="Declaration"
public static let MAX_TRIANGLES = VisibilityBufferView.MAX_TRIANGLES
```

The maximum number of triangles in a visibility buffer.

### MAX_VISIBILITY_INSTANCES

```swift title="Declaration"
public static let MAX_VISIBILITY_INSTANCES = VisibilityBufferView.MAX_INSTANCES
```

The maximum number of instances in a visibility buffer.

### MAX_HW_TRIANGLES

```swift title="Declaration"
public static let MAX_HW_TRIANGLES = 65536
```

The maximum number of hardware-rasterized triangles per batch.

### isVisibilityBufferDrawingPipeline

```swift title="Declaration"
public let isVisibilityBufferDrawingPipeline = true
```

Whether this pipeline uses a visibility buffer.

### maxRasterSize

```swift title="Declaration"
public var maxRasterSize: Int
```

The maximum screen-space size in pixels of software rasterized triangles.

### maxInstances

```swift title="Declaration"
public override var maxInstances: Int
```

The maximum number of objects per render list.

## Methods

### createView

```swift title="Declaration"
public func createView(width: Int, height: Int, occlusion: Bool = false) -> VisibilityBufferView
```

Creates the visibility buffer of a view.

### render

```swift title="Declaration"
public override func render(
    scene: Object3D,
    camera: Camera,
    width: Int,
    height: Int,
    clearColor: Color = Color(0, 0, 0),
) throws -> MeshletRenderResult
```

Renders a scene through the visibility buffer.

### renderVisibility

```swift title="Declaration"
public func renderVisibility(
    scene: Object3D,
    camera: Camera,
    width: Int,
    height: Int,
    clearColor: Color = Color(0, 0, 0),
) throws -> VisibilityBufferRenderResult
```

Renders a scene to a visibility buffer and resolves it to color and depth.

```js
const resolve = pipeline.resolve( ... );
```

```swift
let rendered = try pipeline.renderVisibility(scene: scene, camera: camera, width: 128, height: 128)
```

### resolve

```swift title="Declaration"
public func resolve(
    _ view: VisibilityBufferView,
    instanceColors: [Color],
    clearColor: Color = Color(0, 0, 0),
    debug: Bool = false,
) -> MeshletRenderResult
```

Resolves a visibility buffer to color and depth on the CPU.

```js
const result = pipeline.resolve( view, instances );
```

```swift
let result = pipeline.resolve(view, instanceColors: [Color(0xffffff)])
```

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

