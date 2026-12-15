---
title: "AnaglyphEffect"
sidebar_label: "AnaglyphEffect"
description: "Creates an anaglyph stereo effect using off-axis stereo projections."
---

```swift title="Declaration"
public final class AnaglyphEffect
```

Creates an anaglyph stereo effect using off-axis stereo projections.

```js
const effect = new AnaglyphEffect( renderer, width, height );
effect.render( scene, camera );
```

```swift
let effect = AnaglyphEffect(renderer: renderer, width: width, height: height)
effect.render(scene, camera)
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, width: Int = 512, height: Int = 512)
```

Creates an anaglyph effect.

## Properties

### colorMatrixLeft

```swift title="Declaration"
public var colorMatrixLeft: Matrix3
```

The color matrix for the left eye.

### colorMatrixRight

```swift title="Declaration"
public var colorMatrixRight: Matrix3
```

The color matrix for the right eye.

### eyeSep

```swift title="Declaration"
public var eyeSep: CGFloat = 0.064
```

The interpupillary distance in world units.

### planeDistance

```swift title="Declaration"
public var planeDistance: CGFloat = 0.5
```

The distance to the zero-parallax virtual screen plane.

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

Renders the scene for both eyes and composites the anaglyph image.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases render targets, material, and full-screen quad resources.

Defined in `Sources/ThreePostprocessing/Effects/AnaglyphEffect.swift` and module `ThreePostprocessing`.

