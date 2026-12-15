---
title: "NodeTextureBinding"
sidebar_label: "NodeTextureBinding"
description: "A texture and sampler binding produced by a node build."
---

```swift title="Declaration"
public struct NodeTextureBinding
```

A texture and sampler binding produced by a node build.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The MSL texture parameter name.

### samplerName

```swift title="Declaration"
public let samplerName: String
```

The MSL sampler parameter name.

### index

```swift title="Declaration"
public let index: Int
```

The binding index.

### node

```swift title="Declaration"
public let node: TextureNode
```

The texture node providing the texture.

### stages

```swift title="Declaration"
public let stages: Set<NodeShaderStage>
```

The stages that sample the texture.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

