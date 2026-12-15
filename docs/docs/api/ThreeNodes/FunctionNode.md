---
title: "FunctionNode"
sidebar_label: "FunctionNode"
description: "A user-defined shader function built from nodes."
---

```swift title="Declaration"
public final class FunctionNode: CodeNode
```

A user-defined shader function built from nodes.

## Initializers

### init

```swift title="Declaration"
public init(
    name: String,
    inputs: [NodeFunctionInput] = [],
    returnType: String = "float",
    nativeCode: String? = nil,
    bodyBuilder: (([Node], NodeBuilder) -> Node)? = nil,
)
```

Creates a function node.

### init (2)

```swift title="Declaration"
public convenience init(
    _ name: String,
    inputs: [(String, String)],
    returnType: String = "float",
    body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
)
```

Creates a function node from named inputs.

## Properties

### returnType

```swift title="Declaration"
public var returnType: String
```

The return type of the function.

### inputs

```swift title="Declaration"
public var inputs: [NodeFunctionInput]
```

The function inputs.

### bodyBuilder

```swift title="Declaration"
public var bodyBuilder: (([Node], NodeBuilder) -> Node)?
```

The node-graph body builder invoked during generation.

### nativeCode

```swift title="Declaration"
public var nativeCode: String?
```

Optional native MSL code. The `{name}` placeholder is replaced by the function name.

## Methods

### native

```swift title="Declaration"
public static func native(
    _ name: String,
    inputs: [(String, String)],
    returnType: String = "float",
    code: String,
) -> FunctionNode
```

Creates a native MSL function from a code template.

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### call

```swift title="Declaration"
public func call(_ arguments: [Node]) -> FunctionCallNode
```

Calls the function with positional arguments.

### call (2)

```swift title="Declaration"
public func call(_ arguments: Node...) -> FunctionCallNode
```

Calls the function with variadic arguments.

### call (3)

```swift title="Declaration"
public func call(_ arguments: [String: Node]) -> FunctionCallNode
```

Calls the function with named arguments ordered by input names.

### compute

```swift title="Declaration"
public func compute(_ count: Int, _ workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node from this function using a one-dimensional invocation count.

```js
const kernel = Fn( () => { /* body */ } )().compute( 64, [ 8 ] );
```

```swift
let kernel = Fn("kernel", returnType: "void") { _, builder in
    return ConstNode(0, nodeType: "void")
}.compute(64, [8])
```

### compute (2)

```swift title="Declaration"
public func compute(dispatchSize: [Int], workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node from this function using an explicit workgroup dispatch size.

```js
const kernel = Fn( () => { /* body */ } )().compute( [ 4, 1, 1 ], [ 64 ] );
```

```swift
let kernel = Fn("kernel", returnType: "void") { _, builder in
    return ConstNode(0, nodeType: "void")
}.compute(dispatchSize: [4, 1, 1], workgroupSize: [64])
```

### compute (3)

```swift title="Declaration"
public func compute(_ dispatchSize: [Int], _ workgroupSize: [Int] = [64]) -> ComputeNode
```

Creates a compute node from this function using an explicit workgroup dispatch size.

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

