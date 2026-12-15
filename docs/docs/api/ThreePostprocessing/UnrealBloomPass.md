---
title: "UnrealBloomPass"
sidebar_label: "UnrealBloomPass"
description: "A post-processing pass that creates a mip-based bloom effect."
---

```swift title="Declaration"
public final class UnrealBloomPass: Pass
```

A post-processing pass that creates a mip-based bloom effect.

The pass extracts bright pixels with a luminosity high pass, blurs five progressively
smaller mip targets with separable Gaussian kernels, composites the mips, and adds the
result to the scene.

```js
const resolution = new THREE.Vector2( window.innerWidth, window.innerHeight );
const bloomPass = new UnrealBloomPass( resolution, 1.5, 0.4, 0.85 );
composer.addPass( bloomPass );
```

```swift
let resolution = Vector2(CGFloat(width), CGFloat(height))
let bloomPass = UnrealBloomPass(resolution: resolution, strength: 1.5, radius: 0.4, threshold: 0.85)
composer.addPass(bloomPass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    resolution: Vector2 = Vector2(256, 256),
    strength: CGFloat = 1,
    radius: CGFloat = 0,
    threshold: CGFloat = 0,
)
```

Creates an unreal bloom pass.

- Parameters:
  - resolution: The effect resolution. Defaults to `(256, 256)`.
  - strength: The bloom strength. Defaults to `1`.
  - radius: The bloom radius in `[0, 1]`. Defaults to `0`.
  - threshold: The luminance threshold. Defaults to `0`.

## Properties

### BlurDirectionX

```swift title="Declaration"
public static let BlurDirectionX = Vector2(1, 0)
```

The horizontal blur direction.

### BlurDirectionY

```swift title="Declaration"
public static let BlurDirectionY = Vector2(0, 1)
```

The vertical blur direction.

### strength

```swift title="Declaration"
public var strength: CGFloat
```

The bloom strength.

### radius

```swift title="Declaration"
public var radius: CGFloat
```

The bloom radius in `[0, 1]`.

### threshold

```swift title="Declaration"
public var threshold: CGFloat
```

The luminance threshold above which pixels contribute to the bloom.

### resolution

```swift title="Declaration"
public var resolution: Vector2
```

The effect resolution.

### clearColor

```swift title="Declaration"
public var clearColor: Color
```

The clear color used for internal passes. Defaults to black.

### nMips

```swift title="Declaration"
public let nMips = 5
```

The number of blur mips.

### renderTargetsHorizontal

```swift title="Declaration"
public private(set) var renderTargetsHorizontal: [MetalRenderTarget] = []
```

The horizontal blur render targets, one per mip.

### renderTargetsVertical

```swift title="Declaration"
public private(set) var renderTargetsVertical: [MetalRenderTarget] = []
```

The vertical blur render targets, one per mip.

### renderTargetBright

```swift title="Declaration"
public private(set) var renderTargetBright: MetalRenderTarget
```

The bright pass render target.

### highPassUniforms

```swift title="Declaration"
public let highPassUniforms: [String: Uniform]
```

The luminosity high pass uniforms.

### materialHighPassFilter

```swift title="Declaration"
public let materialHighPassFilter: ShaderMaterial
```

The luminosity high pass material.

### separableBlurMaterials

```swift title="Declaration"
public let separableBlurMaterials: [ShaderMaterial]
```

The separable blur materials, one per mip.

### compositeMaterial

```swift title="Declaration"
public let compositeMaterial: ShaderMaterial
```

The mip composite material.

### bloomFactors

```swift title="Declaration"
public var bloomFactors: [CGFloat]
```

The mip composite uniform values.

### bloomTintColors

```swift title="Declaration"
public var bloomTintColors: [Vector3]
```

The per-mip bloom tint colors.

### copyUniforms

```swift title="Declaration"
public let copyUniforms: [String: Uniform]
```

The final blend uniforms: `tDiffuse` and `opacity`.

### blendMaterial

```swift title="Declaration"
public let blendMaterial: ShaderMaterial
```

The additive blend material.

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

Runs the bright pass, separable blurs, mip composite, and final scene composite.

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

Resizes the bright target and all mip targets.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
public override func dispose()
```

Disposes all render targets, materials, and quad geometry.

Defined in `Sources/ThreePostprocessing/Passes/UnrealBloomPass.swift` and module `ThreePostprocessing`.

