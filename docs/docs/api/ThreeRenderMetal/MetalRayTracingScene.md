---
title: "MetalRayTracingScene"
sidebar_label: "MetalRayTracingScene"
description: "A Metal hardware ray tracing scene built from ThreeSwift scene geometry."
---

```swift title="Declaration"
public final class MetalRayTracingScene
```

A Metal hardware ray tracing scene built from ThreeSwift scene geometry.

Building a scene creates bottom-level acceleration structures for each unique mesh geometry
and a top-level instance acceleration structure for the mesh and instanced-mesh transforms.
`trace(_:)` dispatches a compute kernel that uses `intersector<triangle_data, instancing>`
and returns asynchronous hit results. Requires a Metal device with ray tracing support.

```js
// Three.js has no core WebGLRenderer acceleration-structure API; ray queries are a native
// Metal capability exposed by this package.
```

```swift
let tracing = try MetalRayTracingScene()
try tracing.build(from: scene)
let hit = try await tracing.trace(MetalRayTracingRay(
    origin: Vector3(-5, 0, 0),
    direction: Vector3(1, 0, 0)
))
```

## Initializers

### init

```swift title="Declaration"
public init(
    device: (any MTLDevice)? = nil,
    commandQueue: (any MTLCommandQueue)? = nil,
) throws
```

Creates a ray tracing context for a Metal device.

- Parameters:
  - device: The Metal device. Defaults to the system default device.
  - commandQueue: An optional command queue owned by the caller.
- Throws: `MetalRayTracingError.unsupportedDevice` when the device lacks ray tracing,
  or `MetalRayTracingError.noCommandQueue` when a queue cannot be created.

### init (2)

```swift title="Declaration"
public convenience init(renderer: MetalRenderer) throws
```

Creates a ray tracing context using a renderer's Metal device and command queue.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The Metal device used for acceleration structure builds and ray queries.

### commandQueue

```swift title="Declaration"
public let commandQueue: any MTLCommandQueue
```

The command queue used for acceleration structure builds and ray queries.

### isBuilt

```swift title="Declaration"
public var isBuilt: Bool
```

Whether a top-level acceleration structure has been built.

### instanceCount

```swift title="Declaration"
public private(set) var instanceCount = 0
```

The number of top-level instances in the latest build.

### geometryCount

```swift title="Declaration"
public private(set) var geometryCount = 0
```

The number of unique bottom-level geometries in the latest build.

### triangleCount

```swift title="Declaration"
public private(set) var triangleCount = 0
```

The sum of triangles across all unique bottom-level geometries in the latest build.

## Methods

### build

```swift title="Declaration"
public func build(from scene: Scene) throws
```

Builds acceleration structures for every `Mesh` and `InstancedMesh` in the scene.

Updates world matrices before collecting instances. Unique geometries share bottom-level
acceleration structures. Meshes with empty or non-triangle geometry are skipped.

### build (2)

```swift title="Declaration"
public func build(
    geometries: [BufferGeometry],
    instances: [MetalRayTracingInstance],
) throws
```

Builds a ray tracing scene from explicit bottom-level geometries and instance transforms.

### mesh

```swift title="Declaration"
public func mesh(atInstance index: Int) -> Mesh?
```

Returns the mesh that produced the top-level instance at `index`, if available.

### geometry

```swift title="Declaration"
public func geometry(atInstance index: Int) -> BufferGeometry?
```

Returns the geometry that produced the top-level instance at `index`, if available.

### trace

```swift title="Declaration"
public func trace(_ rays: [MetalRayTracingRay]) async throws -> [MetalRayTracingHit?]
```

Traces a batch of rays and returns a hit result for each ray, or `nil` for misses.

### trace (2)

```swift title="Declaration"
public func trace(_ ray: MetalRayTracingRay) async throws -> MetalRayTracingHit?
```

Traces a single ray and returns the closest hit, or `nil` when it misses.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases acceleration structures and pipelines.

Defined in `Sources/ThreeRenderMetal/RayTracing/MetalRayTracing.swift` and module `ThreeRenderMetal`.

