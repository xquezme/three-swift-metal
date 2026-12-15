---
title: "BitonicSort"
sidebar_label: "BitonicSort"
description: "A bitonic sorter with a native CPU fallback."
---

```swift title="Declaration"
public final class BitonicSort
```

A bitonic sorter with a native CPU fallback.

The sorter orders elements in a data buffer in ascending order. The count
must be a power of two for the bitonic network to cover the whole buffer.

```js
const sort = new BitonicSort( renderer, dataBuffer, { workgroupSize: 64 } );
sort.compute( renderer );
```

```swift
let sort = BitonicSort(renderer: renderer, dataBuffer: buffer)
sort.compute(renderer)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Options that modify a bitonic sort.

#### Properties

##### workgroupSize

```swift title="Declaration"
public var workgroupSize: Int
```

The preferred workgroup size. The sort limits it to `dispatchSize`.

## Initializers

### init

```swift title="Declaration"
public init(
    renderer: MetalRenderer? = nil,
    dataBuffer: BufferAttribute,
    options: Options = Options(),
)
```

Creates a bitonic sort.

```js
const sort = new BitonicSort( renderer, dataBuffer, { workgroupSize: 64 } );
```

```swift
let sort = BitonicSort(renderer: renderer, dataBuffer: buffer, options: .init(workgroupSize: 64))
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ renderer: MetalRenderer?,
    _ dataBuffer: BufferAttribute,
    options: Options = Options(),
)
```

Creates a bitonic sort with positional renderer and buffer arguments.

### init (3)

```swift title="Declaration"
public convenience init(dataBuffer: BufferAttribute, options: Options = Options())
```

Creates a bitonic sort without a renderer.

## Properties

### renderer

```swift title="Declaration"
public var renderer: MetalRenderer?
```

The renderer used by the GPU path, when one is available.

### dataBuffer

```swift title="Declaration"
public var dataBuffer: BufferAttribute
```

The buffer that holds the data to sort.

### count

```swift title="Declaration"
public let count: Int
```

The number of elements in the data buffer.

### dispatchSize

```swift title="Declaration"
public let dispatchSize: Int
```

The number of invocations in each compute dispatch.

### workgroupSize

```swift title="Declaration"
public let workgroupSize: Int
```

The workgroup size used by the sort.

### localStorage

```swift title="Declaration"
public let localStorage: BufferAttribute
```

A workgroup-scoped buffer for local swaps.

### tempBuffer

```swift title="Declaration"
public let tempBuffer: BufferAttribute
```

A temporary buffer used for global swaps.

### infoStorage

```swift title="Declaration"
public let infoStorage: BufferAttribute
```

The buffer that holds the current algorithm state.

### swapOpCount

```swift title="Declaration"
public let swapOpCount: Int
```

The number of distinct swaps in a complete sort.

### stepCount

```swift title="Declaration"
public let stepCount: Int
```

The number of steps in a complete sort.

### readBufferName

```swift title="Declaration"
public var readBufferName: String = "Data"
```

The name of the buffer that the next step reads.

### flipGlobalNodes

```swift title="Declaration"
public lazy var flipGlobalNodes: [String: GPGPUComputeNode] = [
    "Data": GPGPUComputeNode(
        name: "BitonicSortFlipGlobalData",
        dispatchSize: self.dispatchSize,
        workgroupSize: self.workgroupSize,
    )
```

Compute nodes for global flip swaps.

### disperseGlobalNodes

```swift title="Declaration"
public lazy var disperseGlobalNodes: [String: GPGPUComputeNode] = [
    "Data": GPGPUComputeNode(
        name: "BitonicSortDisperseGlobalData",
        dispatchSize: self.dispatchSize,
        workgroupSize: self.workgroupSize,
    )
```

Compute nodes for global disperse swaps.

### swapLocalFn

```swift title="Declaration"
public lazy var swapLocalFn: GPGPUComputeNode =
```

The node that runs the initial local sort.

### disperseLocalNodes

```swift title="Declaration"
public lazy var disperseLocalNodes: [String: GPGPUComputeNode] = [
    "Data": GPGPUComputeNode(
        name: "BitonicSortDisperseLocalData",
        dispatchSize: self.dispatchSize,
        workgroupSize: self.workgroupSize,
    )
```

Compute nodes for local disperse swaps.

### setAlgoFn

```swift title="Declaration"
public lazy var setAlgoFn: GPGPUComputeNode =
```

The node that advances the algorithm state.

### alignFn

```swift title="Declaration"
public lazy var alignFn: GPGPUComputeNode =
```

The node that copies the temporary result back to the data buffer.

### resetFn

```swift title="Declaration"
public lazy var resetFn: GPGPUComputeNode =
```

The node that resets the algorithm state.

### currentDispatch

```swift title="Declaration"
public var currentDispatch: Int = 0
```

The current step index in a complete sort.

### globalOpsRemaining

```swift title="Declaration"
public var globalOpsRemaining: Int = 0
```

The number of global swaps remaining in the current span.

### globalOpsInSpan

```swift title="Declaration"
public var globalOpsInSpan: Int = 0
```

The number of global swaps in the current span.

## Methods

### computeStep

```swift title="Declaration"
public func computeStep(_ renderer: MetalRenderer? = nil)
```

Executes the next step of the sort and updates the buffers.

```js
sort.computeStep( renderer );
```

```swift
sort.computeStep(renderer)
```

### computeStep (2)

```swift title="Declaration"
public func computeStep(renderer: MetalRenderer?)
```

Executes the next step of the sort.

### compute

```swift title="Declaration"
public func compute(_ renderer: MetalRenderer? = nil)
```

Executes a complete bitonic sort on the data buffer.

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

Executes a complete bitonic sort on the data buffer.

Defined in `Sources/ThreeLoaders/Core/GPGPUSort.swift` and module `ThreeLoaders`.

