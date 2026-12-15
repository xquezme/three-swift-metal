---
title: "Canvas2D"
sidebar_label: "Canvas2D"
description: "A two-dimensional drawing surface that can back a CanvasTexture."
---

```swift title="Declaration"
public protocol Canvas2D: AnyObject
```

A two-dimensional drawing surface that can back a `CanvasTexture`.

```js
const canvas = document.createElement( 'canvas' );
canvas.width = 128;
canvas.height = 128;
const texture = new THREE.CanvasTexture( canvas );
```

```swift
let canvas = CGContextCanvas(width: 128, height: 128)
let texture = CanvasTexture(canvas)
```

## Properties

### width

```swift title="Declaration"
var width: Int
```

The width of the drawing surface in pixels.

### height

```swift title="Declaration"
var height: Int
```

The height of the drawing surface in pixels.

### cgImage

```swift title="Declaration"
var cgImage: CGImage?
```

A snapshot of the current drawing surface contents.

### cgImage (2)

```swift title="Declaration"
public var cgImage: CGImage?
```

A snapshot of the current drawing surface contents.

Sources that are not bitmap-backed return `nil`.

Defined in `Sources/ThreeTextures/Canvas/Canvas2D.swift` and module `ThreeTextures`.

