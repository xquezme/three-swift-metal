---
title: "VisibilityBufferRenderResult"
sidebar_label: "VisibilityBufferRenderResult"
description: "The result of a visibility-buffer render."
---

```swift title="Declaration"
public struct VisibilityBufferRenderResult
```

The result of a visibility-buffer render.

## Properties

### result

```swift title="Declaration"
public let result: MeshletRenderResult
```

The resolved color and depth image.

### view

```swift title="Declaration"
public let view: VisibilityBufferView
```

The visibility buffer of the view.

### softwareTriangleCount

```swift title="Declaration"
public let softwareTriangleCount: Int
```

The number of triangles routed to the software rasterizer.

### hardwareTriangleCount

```swift title="Declaration"
public let hardwareTriangleCount: Int
```

The number of triangles routed to the hardware path.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

