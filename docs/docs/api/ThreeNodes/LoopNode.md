---
title: "LoopNode"
sidebar_label: "LoopNode"
description: "Generates a for loop statement."
---

```swift title="Declaration"
public final class LoopNode: Node
```

Generates a `for` loop statement.

## Initializers

### init

```swift title="Declaration"
public init(_ count: Int, name: String = "i", body: @escaping @MainActor (Node, NodeBuilder) -> Void)
```

Creates a count-based loop.

### init (2)

```swift title="Declaration"
public init(
    start: Int,
    end: Int,
    name: String = "i",
    condition: String = "<",
    body: @escaping @MainActor (Node, NodeBuilder) -> Void,
)
```

Creates a range-based loop.

### init (3)

```swift title="Declaration"
public init(
    startNode: Node?,
    endNode: Node?,
    name: String = "i",
    condition: String = "<",
    body: @escaping @MainActor (Node, NodeBuilder) -> Void,
)
```

Creates a loop with node bounds.

### init (4)

```swift title="Declaration"
public init(
    while conditionNode: Node,
    body: @escaping @MainActor (NodeBuilder) -> Void,
)
```

Creates a while-style loop.

## Properties

### indexName

```swift title="Declaration"
public let indexName: String
```

The loop index name.

### startNode

```swift title="Declaration"
public var startNode: Node?
```

The start value node, or `nil` for zero.

### endNode

```swift title="Declaration"
public var endNode: Node?
```

The end value node, or `nil` for a count-only loop.

### condition

```swift title="Declaration"
public var condition: String
```

The loop comparison operator.

### whileCondition

```swift title="Declaration"
public var whileCondition: Node?
```

An optional while condition.

### body

```swift title="Declaration"
public let body: (Node, NodeBuilder) -> Void
```

The loop body closure.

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

