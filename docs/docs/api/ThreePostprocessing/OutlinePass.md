---
title: "OutlinePass"
sidebar_label: "OutlinePass"
description: "A post-processing pass that renders outlines around selected objects."
---

```swift title="Declaration"
public final class OutlinePass: Pass
```

A post-processing pass that renders outlines around selected objects.

The pass renders a packed depth buffer for unselected geometry, a mask for
selected geometry, detects edges, blurs them at full and half resolution, and
composites the result over the read buffer.

```js
const outlinePass = new OutlinePass( resolution, scene, camera );
composer.addPass( outlinePass );
```

```swift
let outlinePass = OutlinePass(resolution: resolution, scene: scene, camera: camera)
composer.addPass(outlinePass)
```

## Initializers

### init

```swift title="Declaration"
public init(
    resolution: Vector2? = nil,
    scene: Scene,
    camera: Camera,
    selectedObjects: [Object3D] = [],
)
```

Creates an outline pass.

- Parameters:
  - resolution: The effect resolution. Defaults to `256 x 256`.
  - scene: The scene to render.
  - camera: The camera used to render.
  - selectedObjects: The objects that receive an outline.

## Properties

### blurDirectionX

```swift title="Declaration"
public static let blurDirectionX = Vector2(1, 0)
```

Horizontal blur direction.

### blurDirectionY

```swift title="Declaration"
public static let blurDirectionY = Vector2(0, 1)
```

Vertical blur direction.

### renderScene

```swift title="Declaration"
public var renderScene: Scene
```

The scene to render.

### renderCamera

```swift title="Declaration"
public var renderCamera: Camera
```

The camera used to render.

### selectedObjects

```swift title="Declaration"
public var selectedObjects: [Object3D]
```

The selected objects that receive an outline.

### visibleEdgeColor

```swift title="Declaration"
public var visibleEdgeColor: Color
```

The visible edge color.

### hiddenEdgeColor

```swift title="Declaration"
public var hiddenEdgeColor: Color
```

The hidden edge color.

### edgeGlow

```swift title="Declaration"
public var edgeGlow: CGFloat = 0
```

The edge glow multiplier.

### usePatternTexture

```swift title="Declaration"
public var usePatternTexture: Bool = false
```

Whether to apply a pattern texture inside the mask.

### patternTexture

```swift title="Declaration"
public var patternTexture: Texture?
```

The optional pattern texture.

### edgeThickness

```swift title="Declaration"
public var edgeThickness: CGFloat = 1
```

The edge thickness.

### edgeStrength

```swift title="Declaration"
public var edgeStrength: CGFloat = 3
```

The edge strength.

### downSampleRatio

```swift title="Declaration"
public var downSampleRatio: CGFloat = 2
```

The downsampling divisor.

### pulsePeriod

```swift title="Declaration"
public var pulsePeriod: CGFloat = 0
```

The pulse period in seconds; `0` disables pulsing.

### resolution

```swift title="Declaration"
public var resolution: Vector2
```

The effect resolution.

### renderTargetMaskBuffer

```swift title="Declaration"
public private(set) var renderTargetMaskBuffer: MetalRenderTarget
```

The full-resolution mask buffer.

### renderTargetDepthBuffer

```swift title="Declaration"
public private(set) var renderTargetDepthBuffer: MetalRenderTarget
```

The packed depth buffer.

### renderTargetMaskDownSampleBuffer

```swift title="Declaration"
public private(set) var renderTargetMaskDownSampleBuffer: MetalRenderTarget
```

The downsampled mask buffer.

### renderTargetBlurBuffer1

```swift title="Declaration"
public private(set) var renderTargetBlurBuffer1: MetalRenderTarget
```

The first blur buffer.

### renderTargetBlurBuffer2

```swift title="Declaration"
public private(set) var renderTargetBlurBuffer2: MetalRenderTarget
```

The second blur buffer.

### renderTargetEdgeBuffer1

```swift title="Declaration"
public private(set) var renderTargetEdgeBuffer1: MetalRenderTarget
```

The first edge buffer.

### renderTargetEdgeBuffer2

```swift title="Declaration"
public private(set) var renderTargetEdgeBuffer2: MetalRenderTarget
```

The second edge buffer.

### depthMaterial

```swift title="Declaration"
public let depthMaterial: MeshDepthMaterial
```

The material used to render packed depth.

### prepareMaskMaterial

```swift title="Declaration"
public let prepareMaskMaterial: ShaderMaterial
```

The material used to prepare the selection mask.

### edgeDetectionMaterial

```swift title="Declaration"
public let edgeDetectionMaterial: ShaderMaterial
```

The edge detection material.

### separableBlurMaterial1

```swift title="Declaration"
public let separableBlurMaterial1: ShaderMaterial
```

The full-resolution separable blur material.

### separableBlurMaterial2

```swift title="Declaration"
public let separableBlurMaterial2: ShaderMaterial
```

The half-resolution separable blur material.

### overlayMaterial

```swift title="Declaration"
public let overlayMaterial: ShaderMaterial
```

The additive overlay material.

### materialCopy

```swift title="Declaration"
public let materialCopy: ShaderMaterial
```

The copy material used to downsample the mask and finish the pass.

### copyUniforms

```swift title="Declaration"
public let copyUniforms: [String: Uniform]
```

The copy material uniforms.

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

Resizes all internal buffers and updates blur size uniforms.

- Parameters:
  - width: The new width in pixels.
  - height: The new height in pixels.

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

Runs the outline effect and composites it over the read buffer.

- Parameters:
  - renderer: The renderer executing the pass chain.
  - writeBuffer: The write buffer.
  - readBuffer: The read buffer holding the previous pass result.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is active.

Defined in `Sources/ThreePostprocessing/Passes/OutlinePass.swift` and module `ThreePostprocessing`.

