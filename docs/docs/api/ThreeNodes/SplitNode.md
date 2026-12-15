---
title: "SplitNode"
sidebar_label: "SplitNode"
description: "Extracts one or more components from a vector node."
---

```swift title="Declaration"
public final class SplitNode: Node
```

Extracts one or more components from a vector node.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, components: String = "x")
```

Creates a split node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The source node.

### components

```swift title="Declaration"
public let components: String
```

The normalized component swizzle.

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

