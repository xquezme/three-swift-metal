---
title: "ConstNode"
sidebar_label: "ConstNode"
description: "A constant value embedded directly into generated shader code."
---

```swift title="Declaration"
open class ConstNode: InputNode
```

A constant value embedded directly into generated shader code.

## Initializers

### init

```swift title="Declaration"
public override init(_ value: Any, nodeType: String? = nil)
```

Creates a constant node.

## Properties

### isConstNode

```swift title="Declaration"
public var isConstNode: Bool
```

Whether this object is a constant node.

### isWeak

```swift title="Declaration"
public var isWeak = false
```

Whether the constant is an implicit number that adapts to operands.

## Methods

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### float

```swift title="Declaration"
public static func float(_ value: CGFloat) -> ConstNode
```

Creates a float constant.

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

