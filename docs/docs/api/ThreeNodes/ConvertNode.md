---
title: "ConvertNode"
sidebar_label: "ConvertNode"
description: "Converts a node to another node type."
---

```swift title="Declaration"
public final class ConvertNode: Node
```

Converts a node to another node type.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, convertTo: String)
```

Creates a convert node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped node.

### convertTo

```swift title="Declaration"
public let convertTo: String
```

The target type or overloaded type list.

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

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

