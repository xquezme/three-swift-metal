---
title: "BokehPass"
sidebar_label: "BokehPass"
description: "A post-processing pass that applies a depth-of-field bokeh effect."
---

```swift title="Declaration"
public final class BokehPass: Pass
```

A post-processing pass that applies a depth-of-field bokeh effect.

The pass renders the scene with a depth material into an internal RGBA-packed depth target,
then blurs the read buffer using the bokeh shader controlled by `focus`, `aperture`, and
`maxblur`.

```js
const bokehPass = new BokehPass( scene, camera, {
  focus: 500,
  aperture: 5,
  maxblur: 0.01
} );
composer.addPass( bokehPass );
```

```swift
let bokehPass = BokehPass(scene: scene, camera: camera, focus: 500, aperture: 5, maxblur: 0.01)
composer.addPass(bokehPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    scene: Scene,
    camera: Camera,
    focus: CGFloat = 1.0,
    aperture: CGFloat = 0.025,
    maxblur: CGFloat = 1.0,
)
```

Creates a bokeh pass.

- Parameters:
  - scene: The scene to render depth for.
  - camera: The camera.
  - focus: The focus distance along the camera view direction. Defaults to `1`.
  - aperture: The aperture controlling depth of field. Defaults to `0.025`.
  - maxblur: The maximum blur amount. Defaults to `1`.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene to render depth for.

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera providing near and far clip planes.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The pass uniforms: `tColor`, `tDepth`, `focus`, `aspect`, `aperture`, `maxblur`,
`nearClip`, and `farClip`.

### materialBokeh

```swift title="Declaration"
public let materialBokeh: ShaderMaterial
```

The bokeh composite material.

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

Renders packed depth, then composites the bokeh blur.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The destination buffer when not rendering to the canvas.
  - readBuffer: The buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Resizes the depth target and updates the aspect uniform.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes the depth target, materials, and quad geometry.

Defined in `Sources/ThreePostprocessing/Passes/BokehPass.swift` and module `ThreePostprocessing`.

