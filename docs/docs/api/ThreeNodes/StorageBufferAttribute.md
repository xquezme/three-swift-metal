---
title: "StorageBufferAttribute"
sidebar_label: "StorageBufferAttribute"
description: "Backing data for a storage buffer node."
---

```swift title="Declaration"
public final class StorageBufferAttribute: EventDispatcher
```

Backing data for a storage buffer node.

The attribute stores tightly packed little-endian 32-bit elements. The byte layout matches
the Metal storage buffer element layout for the declared type.

```js
const buffer = new THREE.StorageBufferAttribute( 8, 1 );
```

```swift
let buffer = StorageBufferAttribute(8, 1)
```

## Initializers

### init

```swift title="Declaration"
public init(
    count: Int,
    itemSize: Int,
    elementType: String = "float",
    instanced: Bool = true,
    bytes: [UInt8]? = nil,
)
```

Creates a storage buffer with the given element count, item size, and bytes.

### init (2)

```swift title="Declaration"
public convenience init(_ count: Int, _ itemSize: Int)
```

Creates a storage buffer from a count and item size.

### init (3)

```swift title="Declaration"
public convenience init(count: Int, type: String, instanced: Bool = true)
```

Creates a storage buffer for a declared element type.

## Properties

### count

```swift title="Declaration"
public let count: Int
```

The number of elements in the buffer.

### itemSize

```swift title="Declaration"
public let itemSize: Int
```

The number of scalar components per element.

### elementType

```swift title="Declaration"
public let elementType: String
```

The declared element type.

### isStorageInstancedBufferAttribute

```swift title="Declaration"
public var isStorageInstancedBufferAttribute: Bool
```

Whether the buffer is an instanced storage buffer attribute.

### bytes

```swift title="Declaration"
public var bytes: [UInt8]
```

The raw little-endian bytes of the buffer.

### version

```swift title="Declaration"
public var version: Int = 0
```

Incremented when the buffer changes.

### byteStride

```swift title="Declaration"
public var byteStride: Int
```

The byte stride between consecutive elements.

## Methods

### replaceBytes

```swift title="Declaration"
public func replaceBytes(_ newBytes: [UInt8])
```

Replaces the raw bytes and increments the version.

### uint32Values

```swift title="Declaration"
public func uint32Values() -> [UInt32]
```

Returns the raw bytes as 32-bit unsigned integer words.

### int32Values

```swift title="Declaration"
public func int32Values() -> [Int32]
```

Returns the raw bytes as 32-bit signed integer words.

### float32Values

```swift title="Declaration"
public func float32Values() -> [CGFloat]
```

Returns the raw bytes as 32-bit float words.

### readWord

```swift title="Declaration"
public func readWord(at index: Int) -> UInt32
```

Reads one 32-bit word at a scalar element index.

### writeWord

```swift title="Declaration"
public func writeWord(at index: Int, _ value: UInt32)
```

Writes one 32-bit word at a scalar element index.

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

