---
title: "ViewportDepthTextureNode"
sidebar_label: "ViewportDepthTextureNode"
description: "A depth texture node that samples the depth of the current viewport."
---

```swift title="Declaration"
public final class ViewportDepthTextureNode: ViewportTextureNode
```

A depth texture node that samples the depth of the current viewport.

## Initializers

### init

```swift title="Declaration"
public init(
    uvNode: Node? = nil,
    levelNode: Node? = nil,
    depthTexture: DepthTexture? = nil,
)
```

Creates a viewport depth texture node.

- Parameters:
  - uvNode: The texture coordinates to sample. Defaults to the primary UV channel.
  - levelNode: An optional mip level node.
  - depthTexture: An optional depth texture. A shared depth texture is used when omitted.

## Methods

### clone

```swift title="Declaration"
override public func clone() -> ViewportTextureNode
```

Defined in `Sources/ThreeNodes/Display/ViewportTextureNode.swift` and module `ThreeNodes`.

