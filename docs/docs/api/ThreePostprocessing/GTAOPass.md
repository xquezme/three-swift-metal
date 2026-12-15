---
title: "GTAOPass"
sidebar_label: "GTAOPass"
description: "Ground-truth ambient occlusion pass."
---

```swift title="Declaration"
public final class GTAOPass: Pass
```

Ground-truth ambient occlusion pass.

```js
const pass = new GTAOPass( scene, camera );
```

```swift
let pass = GTAOPass(scene: scene, camera: camera)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

Construction parameters for external depth and normal inputs.

#### Properties

##### depthTexture

```swift title="Declaration"
public var depthTexture: Texture?
```

An optional external depth texture. Supplying it disables the internal GBuffer prepass.

##### normalTexture

```swift title="Declaration"
public var normalTexture: Texture?
```

An optional external normal texture.

## Initializers

### init

```swift title="Declaration"
public init(
    scene: Scene,
    camera: Camera,
    width: Int = 512,
    height: Int = 512,
    parameters: Parameters? = nil,
)
```

Creates a GTAO pass.

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene the pass renders.

### camera

```swift title="Declaration"
public let camera: Camera
```

The camera used by the pass.

### width

```swift title="Declaration"
public var width: Int
```

The width of the effect in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the effect in pixels.

### output

```swift title="Declaration"
public var output: Int = 0
```

The output mode.

### blendIntensity

```swift title="Declaration"
public var blendIntensity: CGFloat = 1
```

The AO blend intensity.

### pdRings

```swift title="Declaration"
public var pdRings: CGFloat = 2
```

The number of Poisson denoise rings.

### pdRadiusExponent

```swift title="Declaration"
public var pdRadiusExponent: CGFloat = 2
```

The Poisson denoise radius exponent.

### pdSamples

```swift title="Declaration"
public var pdSamples: Int = 16
```

The Poisson denoise sample count.

### gtaoNoiseTexture

```swift title="Declaration"
public var gtaoNoiseTexture: DataTexture
```

The GTAO magic square noise texture.

### pdNoiseTexture

```swift title="Declaration"
public var pdNoiseTexture: DataTexture
```

The Poisson denoise noise texture.

### gtaoMaterial

```swift title="Declaration"
public var gtaoMaterial: ShaderMaterial
```

The GTAO shader material.

### pdMaterial

```swift title="Declaration"
public var pdMaterial: ShaderMaterial
```

The Poisson denoise material.

### copyMaterial

```swift title="Declaration"
public var copyMaterial: ShaderMaterial
```

The copy material.

### blendMaterial

```swift title="Declaration"
public var blendMaterial: ShaderMaterial
```

The blend material.

### normalMaterial

```swift title="Declaration"
public var normalMaterial = MeshNormalMaterial()
```

The normal prepass material.

### depthRenderMaterial

```swift title="Declaration"
public var depthRenderMaterial: ShaderMaterial
```

The depth preview material.

### gtaoRenderTarget

```swift title="Declaration"
public var gtaoRenderTarget: MetalRenderTarget?
```

The GTAO render target.

### pdRenderTarget

```swift title="Declaration"
public var pdRenderTarget: MetalRenderTarget?
```

The Poisson denoise render target.

### normalRenderTarget

```swift title="Declaration"
public var normalRenderTarget: MetalRenderTarget?
```

The internal GBuffer target, or `nil` when external inputs are active.

### _renderGBuffer

```swift title="Declaration"
public var _renderGBuffer: Bool = true
```

Whether the pass renders the internal GBuffer prepass.

### depthTexture

```swift title="Declaration"
public var depthTexture: Texture?
```

The depth texture used by the pass.

### normalTexture

```swift title="Declaration"
public var normalTexture: Texture?
```

The normal texture used by the pass.

### gtaoMap

```swift title="Declaration"
public var gtaoMap: Texture?
```

The computed AO texture.

## Methods

### setGBuffer

```swift title="Declaration"
public func setGBuffer(_ depthTexture: Texture? = nil, normalTexture: Texture? = nil)
```

Configures the GBuffer inputs.

Passing a depth texture selects external inputs and disables the internal prepass.
Passing no depth texture selects internal inputs and reuses or lazily allocates the
internal GBuffer target. External textures remain owned by the caller.

### setSceneClipBox

```swift title="Declaration"
public func setSceneClipBox(_ box: Box3?)
```

Configures the clip box of the GTAO shader.

Passing a box limits ambient occlusion to the scene bounds. Passing `nil` disables
clip box clipping.

### updateGtaoMaterial

```swift title="Declaration"
public func updateGtaoMaterial(
    radius: CGFloat? = nil,
    distanceExponent: CGFloat? = nil,
    thickness: CGFloat? = nil,
    distanceFallOff: CGFloat? = nil,
    scale: CGFloat? = nil,
    samples: Int? = nil,
    screenSpaceRadius: Bool? = nil,
)
```

Updates the GTAO material from the given parameters.

### updatePdMaterial

```swift title="Declaration"
public func updatePdMaterial(
    lumaPhi: CGFloat? = nil,
    depthPhi: CGFloat? = nil,
    normalPhi: CGFloat? = nil,
    radius: CGFloat? = nil,
    radiusExponent: CGFloat? = nil,
    rings: CGFloat? = nil,
    samples: Int? = nil,
)
```

Updates the Poisson denoise material from the given parameters.

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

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

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreePostprocessing/Passes/AOPasses.swift` and module `ThreePostprocessing`.

