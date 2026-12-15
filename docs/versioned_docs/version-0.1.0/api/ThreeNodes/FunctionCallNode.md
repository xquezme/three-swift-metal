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

Defined in `Sources/ThreeNodes/MathNodes.swift` and module `ThreeNodes`.

