---
title: "WebGLNodePMREMNode"
sidebar_label: "WebGLNodePMREMNode"
description: "A native PMREM environment node state managed by the renderer."
---

```swift title="Declaration"
public final class WebGLNodePMREMNode: Node
```

A native PMREM environment node state managed by the renderer.

## Initializers

### init

```swift title="Declaration"
public init(texture: Texture, environmentTexture: Texture? = nil)
```

Creates a PMREM node from an environment texture.

## Properties

### texture

```swift title="Declaration"
public let texture: Texture
```

The source environment texture.

### environmentTexture

```swift title="Declaration"
public var environmentTexture: Texture?
```

The optional prefiltered texture produced by the renderer.

### usesRendererPMREM

```swift title="Declaration"
public private(set) var usesRendererPMREM = false
```

Whether the renderer PMREM generator owns the prefiltered texture.

## Methods

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### connectRendererGeneratorIfNeeded

```swift title="Declaration"
public func connectRendererGeneratorIfNeeded() -> Bool
```

Connects the node to the renderer PMREM generator when needed.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

