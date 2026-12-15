---
title: "FunctionCallNode"
sidebar_label: "FunctionCallNode"
description: "Invokes a FunctionNode."
---

```swift title="Declaration"
public final class FunctionCallNode: Node
```

Invokes a `FunctionNode`.

## Initializers

### init

```swift title="Declaration"
public init(_ functionNode: FunctionNode, arguments: [Node] = [], parameters: [String: Node] = [:])
```

Creates a function call node.

## Properties

### functionNode

```swift title="Declaration"
public let functionNode: FunctionNode
```

The called function.

### arguments

```swift title="Declaration"
public let arguments: [Node]
```

The call arguments in input order.

### parameters

```swift title="Declaration"
public var parameters: [String: Node]
```

Named parameters provided to the call.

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

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### setParameters

```swift title="Declaration"
public func setParameters(_ parameters: [String: Node]) -> Self
```

Replaces the call parameters.

### getParameters

```swift title="Declaration"
public func getParameters() -> [String: Node]
```

Returns the call parameters.

### compute

```swift title="Declaration"
public func compute(_ count: Int, _ workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node using a one-dimensional invocation count.

### compute (2)

```swift title="Declaration"
public func compute(dispatchSize: [Int], workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node using an explicit workgroup dispatch size per axis.

### compute (3)

```swift title="Declaration"
public func compute(_ dispatchSize: [Int], _ workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node using an explicit workgroup dispatch size per axis.

### computeKernel

```swift title="Declaration"
public func computeKernel(_ workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node with the default workgroup size.

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

