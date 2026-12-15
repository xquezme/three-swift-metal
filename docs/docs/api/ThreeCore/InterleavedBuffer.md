---
title: "InterleavedBuffer"
sidebar_label: "InterleavedBuffer"
description: "A buffer that packs multiple attributes into a single shared array."
---

```swift title="Declaration"
public class InterleavedBuffer
```

A buffer that packs multiple attributes into a single shared array.

```js
const buffer = new THREE.InterleavedBuffer( new Float32Array( 12 ), 3 );
```

```swift
let buffer = InterleavedBuffer(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
```

## Nested Types

### CloneData

```swift title="Declaration"
public struct CloneData: Sendable
```

A context for retaining shared buffer structures while cloning.

```js
const clone = buffer.clone( {} );
```

```swift
var context = InterleavedBuffer.CloneData()
let clone = buffer.clone(&context)
```

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### arrayBuffers

```swift title="Declaration"
public var arrayBuffers: [String: TypedArrayBuffer] = [:]
```

Shared copied buffers keyed by their original view range.

##### interleavedBuffers

```swift title="Declaration"
public var interleavedBuffers: [String: InterleavedBuffer] = [:]
```

Cloned interleaved buffers keyed by UUID.

## Initializers

### init

```swift title="Declaration"
public init(_ array: TypedArray = TypedArray(), _ stride: Int = 1)
```

## Properties

### array

```swift title="Declaration"
public var array: TypedArray
```

A typed array storing the interleaved attribute data.

### stride

```swift title="Declaration"
public var stride: Int
```

The number of typed-array elements per vertex.

### count

```swift title="Declaration"
public private(set) var count: Int
```

The total number of elements in the array.

### usage

```swift title="Declaration"
public var usage: Usage = StaticDrawUsage
```

The intended usage pattern of the data store.

### updateRanges

```swift title="Declaration"
public var updateRanges: [UpdateRange] = []
```

Ranges of data marked for partial GPU upload.

### version

```swift title="Declaration"
public var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true`.

### uuid

```swift title="Declaration"
public let uuid: String
```

The UUID of the interleaved buffer.

### onUploadCallback

```swift title="Declaration"
public var onUploadCallback: (() -> Void)?
```

A callback executed after the renderer transfers data to the GPU.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates the attribute data needs to be uploaded to the GPU.

## Methods

### setUsage

```swift title="Declaration"
public func setUsage(_ value: Usage) -> Self
```

Sets the usage of this interleaved buffer.

### addUpdateRange

```swift title="Declaration"
public func addUpdateRange(_ start: Int, _ count: Int)
```

Adds a range of components to be updated on the GPU.

### clearUpdateRanges

```swift title="Declaration"
public func clearUpdateRanges()
```

Clears all update ranges.

### copy

```swift title="Declaration"
public func copy(_ source: InterleavedBuffer) -> Self
```

Copies the values of the given interleaved buffer to this instance.

### copyAt

```swift title="Declaration"
public func copyAt(_ index1: Int, _ interleavedBuffer: InterleavedBuffer, _ index2: Int) -> Self
```

Copies one vector from the given interleaved buffer into this one.

### set

```swift title="Declaration"
public func set(_ value: TypedArray, offset: Int = 0) -> Self
```

Sets array data in this interleaved buffer.

### set (2)

```swift title="Declaration"
public func set(_ value: [CGFloat], offset: Int = 0) -> Self
```

Sets array data in this interleaved buffer.

### clone

```swift title="Declaration"
public func clone() -> InterleavedBuffer
```

Returns a new interleaved buffer with copied values from this instance.

### clone (2)

```swift title="Declaration"
public func clone(_ data: inout CloneData) -> InterleavedBuffer
```

Returns a new interleaved buffer while retaining shared buffer structures.

### onUpload

```swift title="Declaration"
public func onUpload(_ callback: @escaping () -> Void) -> Self
```

Sets the callback executed after GPU upload.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the interleaved buffer into a JSON-compatible dictionary.

Defined in `Sources/ThreeCore/Buffers/InterleavedBuffer.swift` and module `ThreeCore`.

