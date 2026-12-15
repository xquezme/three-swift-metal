---
title: "BypassNode"
sidebar_label: "BypassNode"
description: "A node that carries out a side-effect node before evaluating another."
---

```swift title="Declaration"
public final class BypassNode: Node
```

A node that carries out a side-effect node before evaluating another.

## Initializers

### init

```swift title="Declaration"
public init(_ sideEffectNode: Node, _ valueNode: Node)
```

Creates a bypass node.

## Properties

### sideEffectNode

```swift title="Declaration"
public let sideEffectNode: Node
```

The node evaluated for its side effects.

### valueNode

```swift title="Declaration"
public let valueNode: Node
```

The value-producing node.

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

