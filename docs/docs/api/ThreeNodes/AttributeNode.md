---
title: "AttributeNode"
sidebar_label: "AttributeNode"
description: "A named vertex attribute consumed by the node graph."
---

```swift title="Declaration"
open class AttributeNode: Node
```

A named vertex attribute consumed by the node graph.

## Initializers

### init

```swift title="Declaration"
public init(_ attributeName: String, nodeType: String? = nil)
```

Creates an attribute node.

## Properties

### attributeName

```swift title="Declaration"
public var attributeName: String
```

The attribute name in the geometry.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getHash

```swift title="Declaration"
override public func getHash(_ builder: NodeBuilder) -> String
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/AccessorNodes.swift` and module `ThreeNodes`.

