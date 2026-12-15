---
title: "TSWMetalPipelineArchive"
sidebar_label: "TSWMetalPipelineArchive"
description: "Public class TSWMetalPipelineArchive in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalPipelineArchive: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(url: URL?, device: (any MTLDevice)?) throws
```

### init (2)

```swift title="Declaration"
public convenience init(url: URL?) throws
```

## Properties

### device

```swift title="Declaration"
@objc public var device: any MTLDevice
```

### archive

```swift title="Declaration"
@objc public var archive: any MTLBinaryArchive
```

### label

```swift title="Declaration"
@objc public var label: String?
```

## Methods

### addRenderPipeline

```swift title="Declaration"
public func addRenderPipeline(descriptor: MTLRenderPipelineDescriptor) throws
```

### addComputePipeline

```swift title="Declaration"
public func addComputePipeline(descriptor: MTLComputePipelineDescriptor) throws
```

### addMeshRenderPipeline

```swift title="Declaration"
public func addMeshRenderPipeline(descriptor: MTLMeshRenderPipelineDescriptor) throws
```

### addLibrary

```swift title="Declaration"
public func addLibrary(descriptor: MTLStitchedLibraryDescriptor) throws
```

### serialize

```swift title="Declaration"
public func serialize(to url: URL) throws
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

