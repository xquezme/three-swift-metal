---
title: "RenderTarget3D"
sidebar_label: "RenderTarget3D"
description: "A 3D render target backed by 3D textures."
---

```swift title="Declaration"
public final class RenderTarget3D: RenderTarget
```

A 3D render target backed by 3D textures.

```js
const renderTarget = new THREE.WebGLRenderTarget3D( 32, 32, 16 );
```

```swift
let renderTarget = RenderTarget3D(32, 32, 16)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ width: Int = 1,
    _ height: Int = 1,
    _ depth: Int = 1,
    _ options: Options = Options(),
)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> RenderTarget3D
```

Defined in `Sources/ThreeCore/RenderTargets/RenderTarget3D.swift` and module `ThreeCore`.

