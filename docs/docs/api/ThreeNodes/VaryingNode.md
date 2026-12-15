---
title: "VaryingNode"
sidebar_label: "VaryingNode"
description: "A node whose value is interpolated between the vertex and fragment stages."
---

```swift title="Declaration"
public final class VaryingNode: Node
```

A node whose value is interpolated between the vertex and fragment stages.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, name: String = "")
```

Creates a varying node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The node computed in the vertex stage.

### varyingName

```swift title="Declaration"
public var varyingName: String
```

The varying field name.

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

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

