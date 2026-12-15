---
title: "StereoEffect"
sidebar_label: "StereoEffect"
description: "Renders a scene stereoscopically with a left and right eye camera."
---

```swift title="Declaration"
public struct StereoEffect
```

Renders a scene stereoscopically with a left and right eye camera.

```js
const effect = new StereoEffect( renderer );
effect.setEyeSeparation( 0.064 );
effect.render( scene, camera );
```

```swift
let effect = StereoEffect(renderer: renderer)
effect.setEyeSeparation(0.064)
effect.render(scene: scene, camera: camera)
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer)
```

## Methods

### setEyeSeparation

```swift title="Declaration"
public func setEyeSeparation(_ eyeSeparation: CGFloat)
```

Sets the inter-ocular eye separation.

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int)
```

Resizes the renderer canvas.

### render

```swift title="Declaration"
public func render(scene: Scene, camera: PerspectiveCamera)
```

Updates the stereo cameras and renders both eyes.

Defined in `Sources/ThreeHelpers/Effects/StereoEffect.swift` and module `ThreeHelpers`.

