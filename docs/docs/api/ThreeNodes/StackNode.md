---
title: "StackNode"
sidebar_label: "StackNode"
description: "Manages an ordered list of statement nodes."
---

```swift title="Declaration"
public final class StackNode: Node
```

Manages an ordered list of statement nodes.

## Initializers

### init

```swift title="Declaration"
public init(parent: StackNode? = nil)
```

Creates a stack node.

## Properties

### nodes

```swift title="Declaration"
public var nodes: [Node] = []
```

The nodes added to the stack.

### outputNode

```swift title="Declaration"
public var outputNode: Node?
```

An optional output node.

### parent

```swift title="Declaration"
public weak var parent: StackNode?
```

An optional parent stack.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### addToStack

```swift title="Declaration"
public func addToStack(_ node: Node) -> Self
```

Adds a node to the stack.

### addToStack (2)

```swift title="Declaration"
public func addToStack(_ nodes: [Node]) -> Self
```

Adds nodes to the stack.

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

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

