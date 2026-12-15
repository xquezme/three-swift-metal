---
title: "WebGLArrayRenderTarget"
sidebar_label: "WebGLArrayRenderTarget"
description: "A render target backed by array texture storage."
---

```swift title="Declaration"
public final class WebGLArrayRenderTarget: RenderTarget
```

A render target backed by array texture storage.

```js
const target = new THREE.WebGLArrayRenderTarget( 32, 32, 4 );
```

```swift
let target = WebGLArrayRenderTarget(32, 32, 4)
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
public override func clone() -> WebGLArrayRenderTarget
```

Defined in `Sources/ThreeCore/RenderTargets/WebGLRenderTarget.swift` and module `ThreeCore`.

