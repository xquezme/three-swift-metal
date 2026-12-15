---
title: "MetalRayTracingError"
sidebar_label: "MetalRayTracingError"
description: "Errors raised while building or tracing Metal acceleration structures."
---

```swift title="Declaration"
public enum MetalRayTracingError: Error, CustomStringConvertible, Sendable, Equatable
```

Errors raised while building or tracing Metal acceleration structures.

## Enumeration Cases

### unsupportedDevice

```swift title="Declaration"
case unsupportedDevice
```

The Metal device does not support hardware ray tracing.

### noCommandQueue

```swift title="Declaration"
case noCommandQueue
```

A command queue could not be created.

### emptyGeometry

```swift title="Declaration"
case emptyGeometry
```

The input geometry has no triangle positions.

### emptyScene

```swift title="Declaration"
case emptyScene
```

The scene contains no traceable mesh instances.

### accelerationStructureCreation

```swift title="Declaration"
case accelerationStructureCreation
```

Metal could not allocate an acceleration structure resource.

### commandBuffer

```swift title="Declaration"
case commandBuffer
```

An acceleration structure or ray query command buffer failed.

### notBuilt

```swift title="Declaration"
case notBuilt
```

No acceleration structure has been built yet.

### shaderCompilation

```swift title="Declaration"
case shaderCompilation(String)
```

Ray sources failed to compile.

### pipelineCreation

```swift title="Declaration"
case pipelineCreation
```

The ray tracing compute pipeline could not be created.

### invalidRay

```swift title="Declaration"
case invalidRay
```

A ray has a zero-length or non-finite direction.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeRenderMetal/RayTracing/MetalRayTracing.swift` and module `ThreeRenderMetal`.

