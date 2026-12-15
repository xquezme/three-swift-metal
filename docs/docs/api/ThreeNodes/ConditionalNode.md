---
title: "ConditionalNode"
sidebar_label: "ConditionalNode"
description: "Selects one of two values based on a condition."
---

```swift title="Declaration"
public final class ConditionalNode: Node
```

Selects one of two values based on a condition.

## Initializers

### init

```swift title="Declaration"
public init(_ condNode: Node, _ ifNode: Node, _ elseNode: Node? = nil)
```

Creates a conditional node.

## Properties

### condNode

```swift title="Declaration"
public let condNode: Node
```

The condition node.

### ifNode

```swift title="Declaration"
public let ifNode: Node
```

The value used when the condition is true.

### elseNode

```swift title="Declaration"
public let elseNode: Node?
```

The optional value used when the condition is false.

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

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

