---
title: "ParallaxBarrierEffect"
sidebar_label: "ParallaxBarrierEffect"
description: "Creates a parallax barrier stereo effect using left and right eye render targets."
---

```swift title="Declaration"
public final class ParallaxBarrierEffect
```

Creates a parallax barrier stereo effect using left and right eye render targets.

```js
const effect = new ParallaxBarrierEffect( renderer );
effect.render( scene, camera );
```

```swift
let effect = ParallaxBarrierEffect(renderer: renderer)
effect.render(scene, camera)
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer)
```

Creates a parallax barrier effect for the given renderer.

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

Resizes the effect and its eye render targets.

### render

```swift title="Declaration"
public func render(_ scene: Scene, _ camera: PerspectiveCamera)
```

Renders the scene into the left and right eye targets and composites them.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases render targets, material, and full-screen quad resources.

Defined in `Sources/ThreePostprocessing/Effects/ParallaxBarrierEffect.swift` and module `ThreePostprocessing`.

