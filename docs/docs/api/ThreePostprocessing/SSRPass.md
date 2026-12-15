---
title: "SSRPass"
sidebar_label: "SSRPass"
description: "A post-processing pass that computes screen-space reflections."
---

```swift title="Declaration"
public final class SSRPass: Pass
```

A post-processing pass that computes screen-space reflections.

```js
const ssrPass = new SSRPass( { renderer, scene, camera, width, height } );
composer.addPass( ssrPass );
```

```swift
let ssrPass = SSRPass(renderer: renderer, scene: scene, camera: camera)
composer.addPass(ssrPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    renderer: MetalRenderer,
    scene: Scene,
    camera: Camera,
    width: Int = 512,
    height: Int = 512,
    selects: [Object3D]? = nil,
    bouncing: Bool = false,
    groundReflector: ReflectorForSSRPass? = nil,
)
```

Creates an SSR pass.

- Parameters:
  - renderer: The renderer.
  - scene: The scene to render.
  - camera: The camera.
  - width: The width in pixels. Defaults to `512`.
  - height: The height in pixels. Defaults to `512`.
  - selects: Objects affected by selective SSR.
  - bouncing: Whether to bounce reflections through the previous frame.
  - groundReflector: An optional ground reflector.

## Properties

### width

```swift title="Declaration"
public var width: Int
```

The pass width in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The pass height in pixels.

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

The renderer used for the reflector pass.

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene rendered by the pass.

### camera

```swift title="Declaration"
public let camera: Camera
```

The camera used by the pass.

### groundReflector

```swift title="Declaration"
public var groundReflector: ReflectorForSSRPass?
```

An optional ground reflector.

### opacity

```swift title="Declaration"
public var opacity: CGFloat
```

Reflection opacity.

### output

```swift title="Declaration"
public var output: SSRPassOutput = .default
```

Output mode.

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat
```

Maximum reflection distance.

### thickness

```swift title="Declaration"
public var thickness: CGFloat
```

Reflection thickness cutoff.

### blur

```swift title="Declaration"
public var blur: Bool = true
```

Whether to blur reflections.

### selects

```swift title="Declaration"
public var selects: [Object3D]?
```

Selected objects when selective.

### selective

```swift title="Declaration"
public private(set) var selective: Bool
```

Whether selective rendering is enabled.

### bouncing

```swift title="Declaration"
public var bouncing: Bool
```

Whether reflections bounce through the previous frame.

### distanceAttenuation

```swift title="Declaration"
public var distanceAttenuation: Bool = true
```

Whether distance attenuation is enabled.

### fresnel

```swift title="Declaration"
public var fresnel: Bool = true
```

Whether the Fresnel term is enabled.

### infiniteThick

```swift title="Declaration"
public var infiniteThick: Bool = false
```

Whether infinite thickness is enabled.

### resolutionScale

```swift title="Declaration"
public var resolutionScale: CGFloat = 1
```

The resolution scale in the range `0...1`.

### beautyRenderTarget

```swift title="Declaration"
public private(set) var beautyRenderTarget: MetalRenderTarget
```

The beauty render target.

### prevRenderTarget

```swift title="Declaration"
public private(set) var prevRenderTarget: MetalRenderTarget
```

The previous-frame target used for bouncing.

### normalRenderTarget

```swift title="Declaration"
public private(set) var normalRenderTarget: MetalRenderTarget
```

The normal render target.

### metalnessRenderTarget

```swift title="Declaration"
public private(set) var metalnessRenderTarget: MetalRenderTarget
```

The metalness render target.

### ssrRenderTarget

```swift title="Declaration"
public private(set) var ssrRenderTarget: MetalRenderTarget
```

The screen-space reflection target.

### blurRenderTarget

```swift title="Declaration"
public private(set) var blurRenderTarget: MetalRenderTarget
```

The first blur target.

### blurRenderTarget2

```swift title="Declaration"
public private(set) var blurRenderTarget2: MetalRenderTarget
```

The second blur target.

### ssrMaterial

```swift title="Declaration"
public let ssrMaterial: ShaderMaterial
```

The SSR material.

### normalMaterial

```swift title="Declaration"
public let normalMaterial: MeshNormalMaterial
```

The normal override material.

### metalnessOnMaterial

```swift title="Declaration"
public let metalnessOnMaterial: MeshBasicMaterial
```

The selected-object metalness material.

### metalnessOffMaterial

```swift title="Declaration"
public let metalnessOffMaterial: MeshBasicMaterial
```

The unselected-object metalness material.

### blurMaterial

```swift title="Declaration"
public let blurMaterial: ShaderMaterial
```

The first blur material.

### blurMaterial2

```swift title="Declaration"
public let blurMaterial2: ShaderMaterial
```

The second blur material.

### depthRenderMaterial

```swift title="Declaration"
public let depthRenderMaterial: ShaderMaterial
```

The depth output material.

### copyMaterial

```swift title="Declaration"
public let copyMaterial: ShaderMaterial
```

The copy/compositing material.

### originalClearColor

```swift title="Declaration"
public var originalClearColor = Color()
```

The clear color preserved across internal renders.

### tempColor

```swift title="Declaration"
public var tempColor = Color()
```

Temporary color storage.

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the render targets, materials, and quad geometry.

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Resizes the internal targets and updates shader definitions and uniforms.

- Parameters:
  - width: The width in pixels.
  - height: The height in pixels.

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

Renders beauty, normals, SSR, blur, and the selected output.

Defined in `Sources/ThreePostprocessing/Passes/SSRPass.swift` and module `ThreePostprocessing`.

