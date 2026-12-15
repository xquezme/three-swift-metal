---
title: "WebGLNodeEnvironmentNode"
sidebar_label: "WebGLNodeEnvironmentNode"
description: "An environment texture node selected from the scene environment."
---

```swift title="Declaration"
public final class WebGLNodeEnvironmentNode: Node
```

An environment texture node selected from the scene environment.

## Initializers

### init

```swift title="Declaration"
public init(texture: Texture, intensity: CGFloat = 1)
```

Creates an environment node.

## Properties

### texture

```swift title="Declaration"
public let texture: Texture
```

The environment texture.

### textureNode

```swift title="Declaration"
public let textureNode: TextureNode
```

The texture sampling node.

### isCube

```swift title="Declaration"
public let isCube: Bool
```

Whether the texture is a cube texture.

### intensityUniform

```swift title="Declaration"
public let intensityUniform: UniformNode
```

The environment intensity uniform.

### intensity

```swift title="Declaration"
public private(set) var intensity: CGFloat
```

The current intensity.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
```

### setIntensity

```swift title="Declaration"
public func setIntensity(_ value: CGFloat)
```

Updates the environment intensity.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

