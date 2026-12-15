---
title: "ArrayNode"
sidebar_label: "ArrayNode"
description: "Represents a shader array of node values."
---

```swift title="Declaration"
public final class ArrayNode: Node
```

Represents a shader array of node values.

## Initializers

### init

```swift title="Declaration"
public init(_ nodeType: String?, _ count: Int, _ values: [Node]? = nil)
```

Creates an array node.

### init (2)

```swift title="Declaration"
public convenience init(_ values: [Node])
```

Creates an array node from a list of values.

## Properties

### count

```swift title="Declaration"
public let count: Int
```

The number of elements in the array.

### values

```swift title="Declaration"
public let values: [Node]?
```

The element values, when supplied.

### isArrayNode

```swift title="Declaration"
public var isArrayNode: Bool
```

Whether this object is an array node.

## Methods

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

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/TSL/TSLIrradianceNodes.swift` and module `ThreeNodes`.

