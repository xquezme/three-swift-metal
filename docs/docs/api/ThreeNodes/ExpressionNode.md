---
title: "ExpressionNode"
sidebar_label: "ExpressionNode"
description: "Emits a raw shader expression from generated code."
---

```swift title="Declaration"
public final class ExpressionNode: Node
```

Emits a raw shader expression from generated code.

## Initializers

### init

```swift title="Declaration"
public init(_ expression: String, type: String = "float", isConst: Bool = false)
```

Creates an expression node.

## Properties

### expression

```swift title="Declaration"
public var expression: String
```

The expression snippet.

### isConst

```swift title="Declaration"
public var isConst: Bool
```

Whether the expression wraps a constant.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

