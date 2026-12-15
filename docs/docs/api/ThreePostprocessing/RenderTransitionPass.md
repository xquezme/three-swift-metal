---
title: "RenderTransitionPass"
sidebar_label: "RenderTransitionPass"
description: "Renders a transition between two scenes with an optional mask texture."
---

```swift title="Declaration"
public final class RenderTransitionPass: Pass
```

Renders a transition between two scenes with an optional mask texture.

```js
const pass = new RenderTransitionPass( sceneA, cameraA, sceneB, cameraB );
```

```swift
let pass = RenderTransitionPass(sceneA: sceneA, cameraA: cameraA, sceneB: sceneB, cameraB: cameraB)
```

## Initializers

### init

```swift title="Declaration"
public init(sceneA: Scene, cameraA: Camera, sceneB: Scene, cameraB: Camera)
```

## Properties

### sceneA

```swift title="Declaration"
public let sceneA: Scene
```

### cameraA

```swift title="Declaration"
public let cameraA: Camera
```

### sceneB

```swift title="Declaration"
public let sceneB: Scene
```

### cameraB

```swift title="Declaration"
public let cameraB: Camera
```

### material

```swift title="Declaration"
public let material: ShaderMaterial
```

### mixRatio

```swift title="Declaration"
public var mixRatio: CGFloat
```

### useTexture

```swift title="Declaration"
public var useTexture: Bool
```

### textureThreshold

```swift title="Declaration"
public var textureThreshold: CGFloat
```

## Methods

### setTexture

```swift title="Declaration"
public func setTexture(_ texture: Texture?)
```

### setTextureThreshold

```swift title="Declaration"
public func setTextureThreshold(_ value: CGFloat)
```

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

Defined in `Sources/ThreePostprocessing/Core/RenderTransitionPass.swift` and module `ThreePostprocessing`.

