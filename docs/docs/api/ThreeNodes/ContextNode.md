---
title: "ContextNode"
sidebar_label: "ContextNode"
description: "Overrides builder context while evaluating a wrapped node."
---

```swift title="Declaration"
public final class ContextNode: Node
```

Overrides builder context while evaluating a wrapped node.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, _ contextValues: [String: Any] = [:])
```

Creates a context node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped node.

### contextValues

```swift title="Declaration"
public var contextValues: [String: Any]
```

Context overrides applied while building the wrapped node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getScope

```swift title="Declaration"
override public func getScope() -> Node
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

