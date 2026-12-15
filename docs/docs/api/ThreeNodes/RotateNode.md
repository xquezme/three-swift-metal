---
title: "RotateNode"
sidebar_label: "RotateNode"
description: "Applies a 2D or 3D rotation to a position node."
---

```swift title="Declaration"
public final class RotateNode: Node
```

Applies a 2D or 3D rotation to a position node.

## Initializers

### init

```swift title="Declaration"
public init(_ positionNode: Node, _ rotationNode: Node, order: String = "XYZ")
```

Creates a rotate node.

## Properties

### positionNode

```swift title="Declaration"
public let positionNode: Node
```

The position node to rotate.

### rotationNode

```swift title="Declaration"
public let rotationNode: Node
```

The rotation angle or Euler rotation node.

### isRotateNode

```swift title="Declaration"
public var isRotateNode: Bool
```

Whether this object is a rotate node.

## Methods

### setOrder

```swift title="Declaration"
public func setOrder(_ value: String) -> Self
```

Sets the Euler rotation order.

### getOrder

```swift title="Declaration"
public func getOrder() -> String
```

Returns the Euler rotation order.

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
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

Defined in `Sources/ThreeNodes/TSL/TSLMathMoreNodes.swift` and module `ThreeNodes`.

