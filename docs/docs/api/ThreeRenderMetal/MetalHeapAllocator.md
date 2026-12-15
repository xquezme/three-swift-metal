---
title: "MetalHeapAllocator"
sidebar_label: "MetalHeapAllocator"
description: "A Metal heap allocator for sub-allocating buffers and textures from shared device memory."
---

```swift title="Declaration"
public struct MetalHeapAllocator
```

A Metal heap allocator for sub-allocating buffers and textures from shared device memory.

Heap allocation reduces per-resource driver overhead and improves locality for renderer
resources with matching storage and hazard-tracking modes.

```js
// Three.js has no direct heap allocator API; this exposes native Metal sub-allocation.
```

```swift
let heap = try MetalHeapAllocator(size: 8 * 1024 * 1024, storageMode: .shared)
let buffer = try heap.makeBuffer(length: 1024, options: .storageModeShared)
```

## Initializers

### init

```swift title="Declaration"
public init(
    device: (any MTLDevice)? = nil,
    size: Int = 16 * 1024 * 1024,
    storageMode: MTLStorageMode = .private,
) throws
```

Creates a heap with the requested size and storage mode.

- Parameters:
  - device: The Metal device. Defaults to the system default device.
  - size: The heap size in bytes.
  - storageMode: The storage mode for allocations from the heap.
- Throws: `MetalRenderError.noDevice` when no device is available, or
  `MetalRenderError.bufferCreation` when the heap cannot be created.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The device that owns the heap.

### heap

```swift title="Declaration"
public let heap: any MTLHeap
```

The underlying Metal heap.

### size

```swift title="Declaration"
public var size: Int
```

The heap capacity in bytes.

### usedSize

```swift title="Declaration"
public var usedSize: Int
```

The number of bytes currently allocated from the heap.

### currentAllocatedSize

```swift title="Declaration"
public var currentAllocatedSize: Int
```

The currently committed heap size in bytes.

## Methods

### maxAvailableSize

```swift title="Declaration"
public func maxAvailableSize(alignment: Int = 256) -> Int
```

The largest allocation the heap can currently satisfy with the given alignment.

### makeBuffer

```swift title="Declaration"
public func makeBuffer(
    length: Int,
    options: MTLResourceOptions? = nil,
) throws -> any MTLBuffer
```

Allocates a buffer from the heap.

### makeTexture

```swift title="Declaration"
public func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture
```

Allocates a texture from the heap using a descriptor.

### setPurgeableState

```swift title="Declaration"
public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState
```

Sets the purgeable state for the heap and returns the previous state.

Defined in `Sources/ThreeRenderMetal/Resources/MetalHeapAllocator.swift` and module `ThreeRenderMetal`.

