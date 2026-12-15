---
title: "StructNode"
sidebar_label: "StructNode"
description: "Constructs a value of a generated structure type."
---

```swift title="Declaration"
public final class StructNode: Node
```

Constructs a value of a generated structure type.

## Initializers

### init

```swift title="Declaration"
public init(_ structTypeNode: StructTypeNode, values: [String: Node])
```

Creates a struct node.

### init (2)

```swift title="Declaration"
public convenience init(_ structTypeNode: StructTypeNode, values: [Node])
```

Creates a struct node from positional values.

## Properties

### structTypeNode

```swift title="Declaration"
public let structTypeNode: StructTypeNode
```

The structure type node.

### values

```swift title="Declaration"
public let values: [String: Node]
```

The member values keyed by member name.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getMemberType

```swift title="Declaration"
override public func getMemberType(_ builder: NodeBuilder, _ name: String) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

