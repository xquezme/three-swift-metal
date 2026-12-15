---
title: "VarNode"
sidebar_label: "VarNode"
description: "A node that declares its wrapped node in a shader variable."
---

```swift title="Declaration"
public final class VarNode: Node
```

A node that declares its wrapped node in a shader variable.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, name: String? = nil, readOnly: Bool = false)
```

Creates a variable node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped node.

### variableName

```swift title="Declaration"
public var variableName: String?
```

An optional variable name.

### readOnly

```swift title="Declaration"
public let readOnly: Bool
```

Whether the variable is read-only.

### isVarNode

```swift title="Declaration"
public var isVarNode: Bool
```

Whether this object is a variable node.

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

### getElementType

```swift title="Declaration"
override public func getElementType(_ builder: NodeBuilder) -> String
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

