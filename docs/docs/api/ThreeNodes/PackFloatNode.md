---
title: "PackFloatNode"
sidebar_label: "PackFloatNode"
description: "Packs floating-point components of a vector into an unsigned 32-bit integer."
---

```swift title="Declaration"
public final class PackFloatNode: Node
```

Packs floating-point components of a vector into an unsigned 32-bit integer.

## Initializers

### init

```swift title="Declaration"
public init(_ encoding: String, _ vectorNode: Node, layout: String = "2x16")
```

Creates a pack float node.

## Properties

### encoding

```swift title="Declaration"
public let encoding: String
```

The numeric encoding, such as `snorm`, `unorm`, or `float16`.

### vectorNode

```swift title="Declaration"
public let vectorNode: Node
```

The vector node to pack.

### layout

```swift title="Declaration"
public let layout: String
```

The component layout, either `2x16` or `4x8`.

### isPackFloatNode

```swift title="Declaration"
public var isPackFloatNode: Bool
```

Whether this object is a pack float node.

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

