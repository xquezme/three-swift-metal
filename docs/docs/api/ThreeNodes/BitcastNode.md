---
title: "BitcastNode"
sidebar_label: "BitcastNode"
description: "Reinterprets the bit representation of a value as another type."
---

```swift title="Declaration"
public final class BitcastNode: Node
```

Reinterprets the bit representation of a value as another type.

## Initializers

### init

```swift title="Declaration"
public init(_ valueNode: Node, _ conversionType: String, inputType: String? = nil)
```

Creates a bitcast node.

## Properties

### valueNode

```swift title="Declaration"
public let valueNode: Node
```

The value node to convert.

### conversionType

```swift title="Declaration"
public let conversionType: String
```

The target conversion type.

### inputType

```swift title="Declaration"
public let inputType: String?
```

The expected input type, when given.

### isBitcastNode

```swift title="Declaration"
public var isBitcastNode: Bool
```

Whether this object is a bitcast node.

## Methods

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

