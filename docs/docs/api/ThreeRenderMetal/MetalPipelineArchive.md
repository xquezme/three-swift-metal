---
title: "MetalPipelineArchive"
sidebar_label: "MetalPipelineArchive"
description: "A wrapper for compiling render, compute, and mesh pipeline functions into a reusable"
---

```swift title="Declaration"
public final class MetalPipelineArchive
```

A wrapper for compiling render, compute, and mesh pipeline functions into a reusable
`MTLBinaryArchive`.

Archives can be loaded from a URL to avoid shader compilation on launch, updated with new
pipeline descriptors, and serialized back to disk. The wrapper exposes the rendering, compute,
tile, and mesh pipeline additions supported by the platform SDK.

```js
// Three.js has no binary shader archive API; this exposes native Metal pipeline archives.
```

```swift
let archive = try MetalPipelineArchive(url: cacheURL)
let descriptor = MTLRenderPipelineDescriptor()
// configure descriptor
try archive.addRenderPipeline(descriptor: descriptor)
try archive.serialize(to: cacheURL)
```

## Initializers

### init

```swift title="Declaration"
public init(url: URL? = nil, device: (any MTLDevice)? = nil) throws
```

Creates or loads a binary archive for a Metal device.

- Parameters:
  - url: An existing archive file to load, or `nil` to create an empty archive.
  - device: The Metal device. Defaults to the system default device.
- Throws: `MetalBinaryArchiveError.noDevice` when no device is available, or
  `MetalBinaryArchiveError.creationFailed` when Metal rejects the descriptor.

## Properties

### device

```swift title="Declaration"
public let device: any MTLDevice
```

The device that owns the archive.

### archive

```swift title="Declaration"
public let archive: any MTLBinaryArchive
```

The underlying Metal binary archive.

### label

```swift title="Declaration"
public var label: String?
```

A diagnostic label for the archive.

## Methods

### addRenderPipeline

```swift title="Declaration"
public func addRenderPipeline(descriptor: MTLRenderPipelineDescriptor) throws
```

Adds a render pipeline descriptor's functions to the archive.

### addComputePipeline

```swift title="Declaration"
public func addComputePipeline(descriptor: MTLComputePipelineDescriptor) throws
```

Adds a compute pipeline descriptor's functions to the archive.

### addMeshRenderPipeline

```swift title="Declaration"
public func addMeshRenderPipeline(descriptor: MTLMeshRenderPipelineDescriptor) throws
```

Adds a mesh render pipeline descriptor's functions to the archive.

### addLibrary

```swift title="Declaration"
public func addLibrary(descriptor: MTLStitchedLibraryDescriptor) throws
```

Adds a stitched library descriptor to the archive.

### serialize

```swift title="Declaration"
public func serialize(to url: URL) throws
```

Serializes the archive to a file URL.

Defined in `Sources/ThreeRenderMetal/Shaders/MetalPipelineArchive.swift` and module `ThreeRenderMetal`.

