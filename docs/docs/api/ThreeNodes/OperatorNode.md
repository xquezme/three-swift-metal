---
title: "OperatorNode"
sidebar_label: "OperatorNode"
description: "Applies a binary or unary language operator to nodes."
---

```swift title="Declaration"
public final class OperatorNode: Node
```

Applies a binary or unary language operator to nodes.

## Initializers

### init

```swift title="Declaration"
public init(_ op: String, _ aNode: Node, _ bNode: Node? = nil, _ extra: [Node] = [])
```

Creates an operator node.

## Properties

### op

```swift title="Declaration"
public let op: String
```

The operator symbol.

### operands

```swift title="Declaration"
public var operands: [Node]
```

The operand nodes.

### isOperatorNode

```swift title="Declaration"
public var isOperatorNode: Bool
```

Whether this object is an operator node.

## Methods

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

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

