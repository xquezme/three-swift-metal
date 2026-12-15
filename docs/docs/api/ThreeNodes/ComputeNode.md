---
title: "ComputeNode"
sidebar_label: "ComputeNode"
description: "Represents a compute shader node."
---

```swift title="Declaration"
public final class ComputeNode: Node
```

Represents a compute shader node.

```js
const computeFn = Fn( () => {
    storageBuffer.element( instanceIndex ).assign( instanceIndex );
} )().compute( 255 );
```

```swift
let computeFn = Fn("writeIndices", returnType: "void") { _, builder in
    _ = builder.build(storageBuffer.element(instanceIndex).assign(instanceIndex), "void")
    return ConstNode(0, nodeType: "void")
}.compute(255)
```

## Initializers

### init

```swift title="Declaration"
public init(_ computeNode: Node, workgroupSize: [Int] = [64])
```

Creates a compute node from a body node and workgroup size.

## Properties

### computeNode

```swift title="Declaration"
public let computeNode: Node
```

The node that defines the compute shader body.

### workgroupSize

```swift title="Declaration"
public var workgroupSize: [Int]
```

The three-dimensional workgroup size.

### count

```swift title="Declaration"
public var count: Int?
```

The total invocation count used for a one-dimensional dispatch.

### dispatchSize

```swift title="Declaration"
public var dispatchSize: [Int]?
```

The explicit workgroup dispatch count per axis.

### onInitFunction

```swift title="Declaration"
public var onInitFunction: (() -> Void)?
```

An optional callback invoked during initialization.

### isComputeNode

```swift title="Declaration"
public var isComputeNode: Bool
```

Whether this object is a compute node.

### dispatchWorkgroups

```swift title="Declaration"
public var dispatchWorkgroups: [Int]
```

The actual workgroup dispatch count per axis.

### gridSize

```swift title="Declaration"
public var gridSize: [Int]
```

The total invocation grid dimensions per axis.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### setName

```swift title="Declaration"
public func setName(_ name: String) -> Self
```

Sets the compute node name.

### onInit

```swift title="Declaration"
public func onInit(_ callback: @escaping () -> Void) -> Self
```

Sets the callback invoked during initialization.

### buildComputeProgram

```swift title="Declaration"
public func buildComputeProgram() throws -> NodeComputeProgram
```

Builds the Metal compute program for this node.

### updateBefore

```swift title="Declaration"
override public func updateBefore(_ frame: NodeFrame)
```

Dispatches this compute node during a node frame update.

The node frame renderer dispatches the kernel when it conforms to the compute scheduler
surface, so node graph frame updates can run compute work automatically.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### executeCPU

```swift title="Declaration"
public func executeCPU() throws
```

Executes this compute node on the CPU reference interpreter.

The interpreter updates the storage buffers and storage textures attached to the graph.
It models workgroup barriers, workgroup shared arrays, and subgroup operations.
Function arguments are bound to the function inputs before interpretation.

### setCount

```swift title="Declaration"
public func setCount(_ count: Int) -> Self
```

Sets the invocation count for a one-dimensional dispatch.

### setDispatchSize

```swift title="Declaration"
public func setDispatchSize(_ dispatchSize: [Int]) -> Self
```

Sets the workgroup dispatch count per axis.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

