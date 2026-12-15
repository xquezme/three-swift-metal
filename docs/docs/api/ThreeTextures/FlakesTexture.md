---
title: "FlakesTexture"
sidebar_label: "FlakesTexture"
description: "Generates a normal-map image with small random flakes for car-paint materials."
---

```swift title="Declaration"
public final class FlakesTexture
```

Generates a normal-map image with small random flakes for car-paint materials.

```js
const texture = new THREE.CanvasTexture( new FlakesTexture() );
```

```swift
let texture = CanvasTexture(FlakesTexture().canvas)
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int = 512, height: Int = 512)
```

Creates a flakes image with the given size.

## Properties

### canvas

```swift title="Declaration"
public let canvas: CGContextCanvas
```

The generated image.

### width

```swift title="Declaration"
public var width: Int
```

The image width in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The image height in pixels.

Defined in `Sources/ThreeTextures/Data/FlakesTexture.swift` and module `ThreeTextures`.

