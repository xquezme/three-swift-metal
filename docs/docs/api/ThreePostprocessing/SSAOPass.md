---
title: "SSAOPass"
sidebar_label: "SSAOPass"
description: "Screen-space ambient occlusion pass."
---

```swift title="Declaration"
public final class SSAOPass: Pass
```

Screen-space ambient occlusion pass.

```js
const pass = new SSAOPass( scene, camera, 512, 512 );
```

```swift
let pass = SSAOPass(scene: scene, camera: camera, width: 512, height: 512)
```

## Initializers

### init

```swift title="Declaration"
public init(scene: Scene, camera: Camera, width: Int = 512, height: Int = 512, kernelSize: Int = 32)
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

### width

```swift title="Declaration"
public var width: Int
```

### height

```swift title="Declaration"
public var height: Int
```

### kernelSize

```swift title="Declaration"
public var kernelSize: Int
```

### kernelRadius

```swift title="Declaration"
public var kernelRadius: CGFloat = 8
```

### kernel

```swift title="Declaration"
public var kernel: [Vector3] = []
```

### minDistance

```swift title="Declaration"
public var minDistance: CGFloat = 0.005
```

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat = 0.1
```

### output

```swift title="Declaration"
public var output: Int = 0
```

### ssaoMaterial

```swift title="Declaration"
public var ssaoMaterial: ShaderMaterial
```

### normalMaterial

```swift title="Declaration"
public var normalMaterial = MeshNormalMaterial()
```

### blurMaterial

```swift title="Declaration"
public var blurMaterial: ShaderMaterial
```

### depthRenderMaterial

```swift title="Declaration"
public var depthRenderMaterial: ShaderMaterial
```

### copyMaterial

```swift title="Declaration"
public var copyMaterial: ShaderMaterial
```

### normalRenderTarget

```swift title="Declaration"
public var normalRenderTarget: MetalRenderTarget?
```

### ssaoRenderTarget

```swift title="Declaration"
public var ssaoRenderTarget: MetalRenderTarget?
```

### blurRenderTarget

```swift title="Declaration"
public var blurRenderTarget: MetalRenderTarget?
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

