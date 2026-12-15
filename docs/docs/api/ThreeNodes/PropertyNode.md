---
title: "PropertyNode"
sidebar_label: "PropertyNode"
description: "A named property variable shared across the node graph."
---

```swift title="Declaration"
public final class PropertyNode: Node
```

A named property variable shared across the node graph.

## Initializers

### init

```swift title="Declaration"
public init(
    nodeType: String,
    name: String? = nil,
    varying: Bool = false,
    placeholderNode: Node? = nil,
)
```

Creates a property node.

### init (2)

```swift title="Declaration"
public convenience init(_ nodeType: String, _ name: String? = nil, _ placeholderNode: Node? = nil)
```

Creates a property node with positional parameters.

## Properties

### varying

```swift title="Declaration"
public let varying: Bool
```

Whether the property is interpolated as a varying.

### placeholderNode

```swift title="Declaration"
public let placeholderNode: Node?
```

An optional placeholder node providing the initial value.

### propertyNameHint

```swift title="Declaration"
public let propertyNameHint: String?
```

The property debug name.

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

