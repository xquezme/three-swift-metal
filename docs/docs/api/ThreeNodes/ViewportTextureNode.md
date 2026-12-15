---
title: "ViewportTextureNode"
sidebar_label: "ViewportTextureNode"
description: "A texture node that samples the contents of the current viewport."
---

```swift title="Declaration"
open class ViewportTextureNode: TextureNode
```

A texture node that samples the contents of the current viewport.

The node caches one framebuffer texture for each render target or canvas target
reference. A node with a `referenceNode` shares the default framebuffer and cache
of that referenced viewport node.

## Initializers

### init

```swift title="Declaration"
public init(
    uvNode: Node? = nil,
    levelNode: Node? = nil,
    framebufferTexture: Texture? = nil,
)
```

Creates a viewport texture node.

- Parameters:
  - uvNode: The texture coordinates to sample. Defaults to the primary UV channel.
  - levelNode: An optional mip level node.
  - framebufferTexture: An optional framebuffer texture. A new framebuffer texture is created when omitted.

## Properties

### generateMipmaps

```swift title="Declaration"
public var generateMipmaps: Bool = false
```

Whether the node should generate mipmaps for the viewport texture.

### defaultFramebuffer

```swift title="Declaration"
public let defaultFramebuffer: Texture
```

The default framebuffer texture used when no reference is active.

### isOutputTextureNode

```swift title="Declaration"
public var isOutputTextureNode: Bool
```

Whether this node emits an output texture.

### referenceNode

```swift title="Declaration"
public var referenceNode: ViewportTextureNode?
```

An optional viewport node that owns the shared framebuffer cache.

## Methods

### getTextureForReference

```swift title="Declaration"
public func getTextureForReference(_ reference: AnyObject? = nil) -> Texture
```

Returns the framebuffer texture for a render target or canvas target reference.

### updateReference

```swift title="Declaration"
public func updateReference(_ frame: NodeFrame) -> Texture
```

Selects the texture for the active render target or canvas target in a frame.

### updateBefore

```swift title="Declaration"
override public func updateBefore(_ frame: NodeFrame)
```

### clone

```swift title="Declaration"
public func clone() -> ViewportTextureNode
```

Returns a copy of this viewport texture node.

Defined in `Sources/ThreeNodes/Display/ViewportTextureNode.swift` and module `ThreeNodes`.

