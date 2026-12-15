---
title: "AssignNode"
sidebar_label: "AssignNode"
description: "Assigns a source node value to a target node."
---

```swift title="Declaration"
public final class AssignNode: Node
```

Assigns a source node value to a target node.

## Initializers

### init

```swift title="Declaration"
public init(_ targetNode: Node, _ sourceNode: Node)
```

Creates an assign node.

## Properties

### targetNode

```swift title="Declaration"
public let targetNode: Node
```

The assignment target.

### sourceNode

```swift title="Declaration"
public let sourceNode: Node
```

The assigned value.

### isAssignNode

```swift title="Declaration"
public var isAssignNode: Bool
```

Whether this object is an assign node.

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

