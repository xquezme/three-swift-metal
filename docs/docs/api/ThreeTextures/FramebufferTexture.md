---
title: "FramebufferTexture"
sidebar_label: "FramebufferTexture"
description: "A texture that receives pixels copied from the current framebuffer."
---

```swift title="Declaration"
open class FramebufferTexture: Texture
```

A texture that receives pixels copied from the current framebuffer.

The native renderer copies a region of the rendered frame into this texture.

```js
const texture = new THREE.FramebufferTexture( 128, 128 );
renderer.copyFramebufferToTexture( texture, new THREE.Vector2() );
```

```swift
let texture = FramebufferTexture(128, 128)
renderer.copyFramebufferToTexture(texture, Vector2())
```

## Initializers

### init

```swift title="Declaration"
public init(_ width: Int = 0, _ height: Int = 0)
```

### init (2)

```swift title="Declaration"
public required convenience init()
```

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

Defined in `Sources/ThreeTextures/Data/FramebufferTexture.swift` and module `ThreeTextures`.

