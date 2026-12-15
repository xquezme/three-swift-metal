---
title: "StructTypeNode"
sidebar_label: "StructTypeNode"
description: "Describes a structure layout used by StructNode."
---

```swift title="Declaration"
public final class StructTypeNode: Node
```

Describes a structure layout used by `StructNode`.

## Initializers

### init

```swift title="Declaration"
public init(_ membersLayout: [StructType.StructMember], name: String? = nil)
```

Creates a struct type node.

## Properties

### membersLayout

```swift title="Declaration"
public let membersLayout: [StructType.StructMember]
```

The member layout in declaration order.

### structName

```swift title="Declaration"
public var structName: String?
```

An optional structure name.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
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

