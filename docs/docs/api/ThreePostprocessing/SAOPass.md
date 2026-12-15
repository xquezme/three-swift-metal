---
title: "SAOPass"
sidebar_label: "SAOPass"
description: "Scalable ambient obscurance pass."
---

```swift title="Declaration"
public final class SAOPass: Pass
```

Scalable ambient obscurance pass.

```js
const pass = new SAOPass( scene, camera );
```

```swift
let pass = SAOPass(scene: scene, camera: camera)
```

## Nested Types

### Output

```swift title="Declaration"
public enum Output: Int
```

#### Enumeration Cases

##### beauty

```swift title="Declaration"
case beauty = 0
```

##### depth

```swift title="Declaration"
case depth = 1
```

##### normal

```swift title="Declaration"
case normal = 2
```

##### ao

```swift title="Declaration"
case ao = 3
```

##### blurredAO

```swift title="Declaration"
case blurredAO = 4
```

##### aoOnly

```swift title="Declaration"
case aoOnly = 5
```

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable
```

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### output

```swift title="Declaration"
public var output: Int = 0
```

##### saoBias

```swift title="Declaration"
public var saoBias: CGFloat = 0.01
```

##### saoIntensity

```swift title="Declaration"
public var saoIntensity: CGFloat = 0.18
```

##### saoScale

```swift title="Declaration"
public var saoScale: CGFloat = 1
```

##### saoSamples

```swift title="Declaration"
public var saoSamples: Int = 2
```

##### saoKernelRadius

```swift title="Declaration"
public var saoKernelRadius: CGFloat = 100
```

##### saoMinResolution

```swift title="Declaration"
public var saoMinResolution: CGFloat = 0
```

##### saoBlur

```swift title="Declaration"
public var saoBlur: Bool = true
```

##### saoBlurRadius

```swift title="Declaration"
public var saoBlurRadius: CGFloat = 8
```

##### saoBlurStdDev

```swift title="Declaration"
public var saoBlurStdDev: CGFloat = 4
```

##### saoBlurDepthCutoff

```swift title="Declaration"
public var saoBlurDepthCutoff: CGFloat = 0.01
```

## Initializers

### init

```swift title="Declaration"
public init(scene: Scene, camera: Camera, resolution: Vector2 = Vector2(256, 256))
```

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

### camera

```swift title="Declaration"
public let camera: Camera
```

### resolution

```swift title="Declaration"
public var resolution: Vector2
```

### output

```swift title="Declaration"
public var output: Output = .beauty
```

### params

```swift title="Declaration"
public var params: Parameters
```

### saoMaterial

```swift title="Declaration"
public var saoMaterial: ShaderMaterial
```

### vBlurMaterial

```swift title="Declaration"
public var vBlurMaterial: ShaderMaterial
```

### hBlurMaterial

```swift title="Declaration"
public var hBlurMaterial: ShaderMaterial
```

### materialCopy

```swift title="Declaration"
public var materialCopy: ShaderMaterial
```

### normalMaterial

```swift title="Declaration"
public var normalMaterial = MeshNormalMaterial()
```

### saoRenderTarget

```swift title="Declaration"
public var saoRenderTarget: MetalRenderTarget?
```

### blurIntermediateRenderTarget

```swift title="Declaration"
public var blurIntermediateRenderTarget: MetalRenderTarget?
```

### normalRenderTarget

```swift title="Declaration"
public var normalRenderTarget: MetalRenderTarget?
```

## Methods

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

