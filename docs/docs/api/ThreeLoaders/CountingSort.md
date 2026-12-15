---
title: "CountingSort"
sidebar_label: "CountingSort"
description: "A reusable counting sort with a native CPU fallback."
---

```swift title="Declaration"
public final class CountingSort
```

A reusable counting sort with a native CPU fallback.

The sort computes a permutation of `[0, count)`. Keys are quantized into
`binCount` bins. Elements in the same bin have an unspecified relative order.

```js
const sort = new CountingSort( count, { binCount: 4096 } );
sort.setBinNode( () => {

	return uint( 0 );

} );
sort.compute( renderer );
```

```swift
let sort = CountingSort(count, binCount: 4096)
sort.setBinNode { index in
    UInt32(index % 4096)
}
sort.compute(renderer)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Options that modify a counting sort.

#### Properties

##### binCount

```swift title="Declaration"
public var binCount: Int
```

The number of bins the key is quantized into.

##### workgroupSize

```swift title="Declaration"
public var workgroupSize: Int
```

The workgroup size of the compute passes.

## Initializers

### init

```swift title="Declaration"
public init(_ count: Int, binCount: Int = 4096, workgroupSize: Int = 256)
```

Creates a counting sort.

```js
const sort = new CountingSort( count, { binCount: 4096, workgroupSize: 256 } );
```

```swift
let sort = CountingSort(count, binCount: 4096, workgroupSize: 256)
```

### init (2)

```swift title="Declaration"
public convenience init(_ count: Int, options: Options)
```

Creates a counting sort with an options value.

### init (3)

```swift title="Declaration"
public convenience init(count: Int, binCount: Int = 4096, workgroupSize: Int = 256)
```

Creates a counting sort with a labeled element count.

### init (4)

```swift title="Declaration"
public convenience init(count: Int, options: Options)
```

Creates a counting sort with a labeled element count and options.

## Properties

### count

```swift title="Declaration"
public let count: Int
```

The number of elements to sort.

### binCount

```swift title="Declaration"
public let binCount: Int
```

The number of bins the key is quantized into.

### workgroupSize

```swift title="Declaration"
public let workgroupSize: Int
```

The workgroup size of the compute passes.

### orderAttribute

```swift title="Declaration"
public let orderAttribute: BufferAttribute
```

The buffer attribute that holds the sorted permutation.

### orderRead

```swift title="Declaration"
public let orderRead: BufferAttribute
```

A shared view of the sorted order buffer for reading.

### orderWrite

```swift title="Declaration"
public let orderWrite: BufferAttribute
```

A shared view of the sorted order buffer for writing.

### binRead

```swift title="Declaration"
public let binRead: BufferAttribute
```

A shared view of the per-element bin buffer for reading.

### binWrite

```swift title="Declaration"
public let binWrite: BufferAttribute
```

A shared view of the per-element bin buffer for writing.

### histogramAtomic

```swift title="Declaration"
public let histogramAtomic: BufferAttribute
```

The per-bin histogram buffer.

### offsetAtomic

```swift title="Declaration"
public let offsetAtomic: BufferAttribute
```

The per-bin offset and scatter cursor buffer.

## Methods

### setBinNode

```swift title="Declaration"
public func setBinNode<B: BinaryInteger>(_ binNode: @escaping (Int) -> B)
```

Stores the bin function used by `compute(_:)`.

The function maps an element index to a bin in `[0, binCount)`.

```js
sort.setBinNode( () => uint( 0 ) );
```

```swift
sort.setBinNode { index in UInt32(index % 4096) }
```

### setBinNode (2)

```swift title="Declaration"
public func setBinNode<B: BinaryInteger>(_ binNode: @escaping () -> B)
```

Stores a constant bin function used by `compute(_:)`.

### setBinNode (3)

```swift title="Declaration"
public func setBinNode(_ binNode: @escaping () -> Node)
```

Stores a constant node function used by `compute(_:)`.

The CPU fallback reads constant input nodes. Use an indexed closure when
the bin changes for each element.

```js
sort.setBinNode( () => uint( 0 ) );
```

```swift
sort.setBinNode { uint(0) }
```

### compute

```swift title="Declaration"
public func compute(_ renderer: MetalRenderer? = nil)
```

Executes a complete counting sort and updates `orderRead`.

This native fallback uses the bin function registered by `setBinNode`
or `computeCPU(_:)`. When no bin function is registered, all elements
use bin zero.

```js
sort.compute( renderer );
```

```swift
sort.compute(renderer)
```

### compute (2)

```swift title="Declaration"
public func compute(renderer: MetalRenderer?)
```

Executes a complete counting sort and updates `orderRead`.

### computeCPU

```swift title="Declaration"
public func computeCPU<B: BinaryInteger>(_ binFn: @escaping (Int) -> B)
```

Executes a complete counting sort on the CPU and updates `orderAttribute`.

```js
sort.computeCPU( ( i ) => i % binCount );
```

```swift
sort.computeCPU { index in UInt32(index % sort.binCount) }
```

### computeCPU (2)

```swift title="Declaration"
public func computeCPU<B: BinaryInteger>(_ binFn: @escaping () -> B)
```

Executes a complete counting sort on the CPU with a constant bin function.

### enableWebGLBuffers

```swift title="Declaration"
public func enableWebGLBuffers()
```

Enables the WebGL storage buffer path for the order buffer.

```js
sort.enableWebGLBuffers();
```

```swift
sort.enableWebGLBuffers()
```

Defined in `Sources/ThreeLoaders/Core/GPGPUSort.swift` and module `ThreeLoaders`.

