---
title: "UnpackFloatNode"
sidebar_label: "UnpackFloatNode"
description: "Unpacks floating-point components of a vector from an unsigned 32-bit integer."
---

```swift title="Declaration"
public final class UnpackFloatNode: Node
```

Unpacks floating-point components of a vector from an unsigned 32-bit integer.

## Initializers

### init

```swift title="Declaration"
public init(_ encoding: String, _ uintNode: Node, layout: String = "2x16")
```

Creates an unpack float node.

## Properties

### encoding

```swift title="Declaration"
public let encoding: String
```

The numeric encoding, such as `snorm`, `unorm`, or `float16`.

### uintNode

```swift title="Declaration"
public let uintNode: Node
```

The unsigned integer node to unpack.

### layout

```swift title="Declaration"
public let layout: String
```

The component layout, either `2x16` or `4x8`.

### isUnpackFloatNode

```swift title="Declaration"
public var isUnpackFloatNode: Bool
```

Whether this object is an unpack float node.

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

Defined in `Sources/ThreeNodes/TSL/TSLPackingNodes.swift` and module `ThreeNodes`.

