---
title: "TSWMetalHeapAllocator"
sidebar_label: "TSWMetalHeapAllocator"
description: "Public class TSWMetalHeapAllocator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalHeapAllocator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(device: (any MTLDevice)?, size: Int, storageMode: MTLStorageMode) throws
```

### init (2)

```swift title="Declaration"
public convenience init(size: Int, storageMode: MTLStorageMode) throws
```

## Properties

### device

```swift title="Declaration"
@objc public var device: any MTLDevice
```

### heap

```swift title="Declaration"
@objc public var heap: any MTLHeap
```

### size

```swift title="Declaration"
@objc public var size: Int
```

### usedSize

```swift title="Declaration"
@objc public var usedSize: Int
```

### currentAllocatedSize

```swift title="Declaration"
@objc public var currentAllocatedSize: Int
```

## Methods

### maxAvailableSize

```swift title="Declaration"
public func maxAvailableSize(alignment: Int) -> Int
```

### maxAvailableSize (2)

```swift title="Declaration"
public func maxAvailableSize() -> Int
```

### makeBuffer

```swift title="Declaration"
public func makeBuffer(length: Int) throws -> any MTLBuffer
```

### makeBuffer (2)

```swift title="Declaration"
public func makeBuffer(length: Int, options rawValue: UInt) throws -> any MTLBuffer
```

### makeTexture

```swift title="Declaration"
public func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture
```

### setPurgeableState

```swift title="Declaration"
public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

