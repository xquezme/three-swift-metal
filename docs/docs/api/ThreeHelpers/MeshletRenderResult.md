---
title: "MeshletRenderResult"
sidebar_label: "MeshletRenderResult"
description: "A CPU-readable render result with color and depth."
---

```swift title="Declaration"
public struct MeshletRenderResult: Sendable, Equatable
```

A CPU-readable render result with color and depth.

## Properties

### width

```swift title="Declaration"
public let width: Int
```

The width of the result in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the result in pixels.

### pixels

```swift title="Declaration"
public let pixels: [UInt8]
```

The row-major RGBA8 pixels, top row first.

### depth

```swift title="Declaration"
public let depth: [CGFloat]
```

The row-major normalized depth values, top row first. Near is zero.

### clusterCount

```swift title="Declaration"
public let clusterCount: Int
```

The number of visible clusters.

### triangleCount

```swift title="Declaration"
public let triangleCount: Int
```

The number of visible triangles.

### softwareTriangleCount

```swift title="Declaration"
public let softwareTriangleCount: Int
```

The number of triangles rasterized in software.

### hardwareTriangleCount

```swift title="Declaration"
public let hardwareTriangleCount: Int
```

The number of triangles drawn by the hardware path.

### drawCallCount

```swift title="Declaration"
public let drawCallCount: Int
```

The number of draw calls.

### color

```swift title="Declaration"
public var color: [UInt8]
```

The RGBA8 pixel bytes.

## Methods

### colorAt

```swift title="Declaration"
public func colorAt(x: Int, y: Int) -> Color?
```

Returns the color at a top-left pixel coordinate.

### depthAt

```swift title="Declaration"
public func depthAt(x: Int, y: Int) -> CGFloat?
```

Returns the normalized depth at a top-left pixel coordinate.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

