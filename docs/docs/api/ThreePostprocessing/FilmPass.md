---
title: "FilmPass"
sidebar_label: "FilmPass"
description: "A post-processing pass that adds animated film grain."
---

```swift title="Declaration"
public final class FilmPass: ShaderPass
```

A post-processing pass that adds animated film grain.

```js
const filmPass = new FilmPass();
composer.addPass( filmPass );
```

```swift
let filmPass = FilmPass()
composer.addPass(filmPass)
```

## Initializers

### init

```swift title="Declaration"
public init(intensity: CGFloat = 0.5, grayscale: Bool = false)
```

Creates a film grain pass.

- Parameters:
  - intensity: The grain intensity in `[0, 1]`. Defaults to `0.5`.
  - grayscale: Whether to convert the result to grayscale. Defaults to `false`.

## Methods

### render

```swift title="Declaration"
public override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

Advances the shader time by the frame delta and renders the pass.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The destination buffer when not rendering to the canvas.
  - readBuffer: The buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

Defined in `Sources/ThreePostprocessing/Shaders/FilmShader.swift` and module `ThreePostprocessing`.

