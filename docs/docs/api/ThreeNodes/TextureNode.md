---
title: "TextureNode"
sidebar_label: "TextureNode"
description: "Samples a two-dimensional texture."
---

```swift title="Declaration"
open class TextureNode: UniformNode
```

Samples a two-dimensional texture.

## Initializers

### init

```swift title="Declaration"
public init(
    _ texture: Texture? = nil,
    uvNode: Node? = nil,
    levelNode: Node? = nil,
    biasNode: Node? = nil,
)
```

Creates a texture node.

## Properties

### texture

```swift title="Declaration"
public var texture: Texture?
```

The texture to sample.

### uvNode

```swift title="Declaration"
public var uvNode: Node
```

The texture coordinates node.

### levelNode

```swift title="Declaration"
public var levelNode: Node?
```

An optional mip level node.

### biasNode

```swift title="Declaration"
public var biasNode: Node?
```

An optional mip bias node.

### isTextureNode

```swift title="Declaration"
public var isTextureNode: Bool
```

Whether this object is a texture node.

### is3D

```swift title="Declaration"
public var is3D: Bool = false
```

Whether this node samples a 3D texture instead of a 2D texture.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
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

Defined in `Sources/ThreeNodes/Nodes/AccessorNodes.swift` and module `ThreeNodes`.

