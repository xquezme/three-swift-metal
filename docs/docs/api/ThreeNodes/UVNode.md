---
title: "UVNode"
sidebar_label: "UVNode"
description: "Reads the primary texture coordinate attribute."
---

```swift title="Declaration"
public final class UVNode: Node
```

Reads the primary texture coordinate attribute.

## Initializers

### init

```swift title="Declaration"
public init(_ index: Int = 0)
```

Creates a UV node.

## Properties

### index

```swift title="Declaration"
public let index: Int
```

The UV channel index.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/AccessorNodes.swift` and module `ThreeNodes`.

