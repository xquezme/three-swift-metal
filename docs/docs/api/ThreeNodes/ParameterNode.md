---
title: "ParameterNode"
sidebar_label: "ParameterNode"
description: "A placeholder variable supplied as a function parameter."
---

```swift title="Declaration"
public final class ParameterNode: Node
```

A placeholder variable supplied as a function parameter.

## Initializers

### init

```swift title="Declaration"
public init(type: String, name: String)
```

Creates a parameter node.

### init (2)

```swift title="Declaration"
public convenience init(_ type: String, _ name: String)
```

Creates a parameter node with positional parameters.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

