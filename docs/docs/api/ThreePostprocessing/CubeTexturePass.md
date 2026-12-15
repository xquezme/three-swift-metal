---
title: "CubeTexturePass"
sidebar_label: "CubeTexturePass"
description: "Renders a cube texture over the full screen as a background pass."
---

```swift title="Declaration"
public final class CubeTexturePass: Pass
```

Renders a cube texture over the full screen as a background pass.

```js
const pass = new CubeTexturePass( camera, cubeTexture );
composer.addPass( pass );
```

```swift
let pass = CubeTexturePass(camera: camera, cubeTexture: cubeTexture)
composer.addPass(pass)
```

## Initializers

### init

```swift title="Declaration"
public init(camera: PerspectiveCamera, cubeTexture: CubeTexture, opacity: CGFloat = 1)
```

## Properties

### camera

```swift title="Declaration"
public let camera: PerspectiveCamera
```

### cubeTexture

```swift title="Declaration"
public var cubeTexture: CubeTexture
```

### opacity

```swift title="Declaration"
public var opacity: CGFloat
```

### scene

```swift title="Declaration"
public let scene = Scene()
```

### cubeCamera

```swift title="Declaration"
public let cubeCamera = PerspectiveCamera()
```

### mesh

```swift title="Declaration"
public let mesh: Mesh
```

### material

```swift title="Declaration"
public let material: MeshBasicMaterial
```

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

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreePostprocessing/Passes/CubeTexturePass.swift` and module `ThreePostprocessing`.

