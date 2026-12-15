---
title: "ArrayElementNode"
sidebar_label: "ArrayElementNode"
description: "Accesses one element of an array-like node."
---

```swift title="Declaration"
open class ArrayElementNode: Node
```

Accesses one element of an array-like node.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, _ indexNode: Node)
```

Creates an array element node.

### init (2)

```swift title="Declaration"
public convenience init(_ node: Node, _ index: Int)
```

Creates an array element node with a constant index.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The array-like node.

### indexNode

```swift title="Declaration"
public let indexNode: Node
```

The element index node.

### isArrayElementNode

```swift title="Declaration"
public var isArrayElementNode: Bool
```

Whether this object is an array element node.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### isCacheable

```swift title="Declaration"
open override func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
open override func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
open override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/TSL/TSLIrradianceNodes.swift` and module `ThreeNodes`.

