---
title: "UniformGroupNode"
sidebar_label: "UniformGroupNode"
description: "A group of uniform nodes that share update timing."
---

```swift title="Declaration"
public final class UniformGroupNode: Node
```

A group of uniform nodes that share update timing.

## Initializers

### init

```swift title="Declaration"
public init(name: String, shared: Bool = false, order: Int = 1, updateType: NodeUpdateType? = nil)
```

Creates a uniform group.

## Properties

### groupName

```swift title="Declaration"
public let groupName: String
```

The group name.

### shared

```swift title="Declaration"
public let shared: Bool
```

Whether the group is shared.

### order

```swift title="Declaration"
public let order: Int
```

The group ordering.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

