---
title: "MemberNode"
sidebar_label: "MemberNode"
description: "Accesses a named member of a structure node."
---

```swift title="Declaration"
public final class MemberNode: Node
```

Accesses a named member of a structure node.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, _ memberName: String)
```

Creates a member node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The structure node.

### memberName

```swift title="Declaration"
public let memberName: String
```

The member name.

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

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

