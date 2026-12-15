---
title: "CGContextCanvas"
sidebar_label: "CGContextCanvas"
description: "A bitmap-backed Canvas2D surface built on CGContext."
---

```swift title="Declaration"
public final class CGContextCanvas: Canvas2D
```

A bitmap-backed `Canvas2D` surface built on `CGContext`.

```js
const canvas = document.createElement( 'canvas' );
const context = canvas.getContext( '2d' );
context.fillRect( 0, 0, 64, 64 );
```

```swift
let canvas = CGContextCanvas(width: 64, height: 64)
canvas.withContext { context in
    context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
}
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int = 1, height: Int = 1)
```

## Properties

### width

```swift title="Declaration"
public let width: Int
```

The width of the drawing surface in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the drawing surface in pixels.

### cgContext

```swift title="Declaration"
public let cgContext: CGContext
```

The underlying CoreGraphics bitmap context.

### cgImage

```swift title="Declaration"
public var cgImage: CGImage?
```

A snapshot of the current drawing surface contents.

## Methods

### withContext

```swift title="Declaration"
public func withContext<T>(_ body: (CGContext) throws -> T) rethrows -> T
```

Runs drawing operations against the underlying context.

### clear

```swift title="Declaration"
public func clear()
```

Clears the drawing surface to transparent black.

Defined in `Sources/ThreeTextures/Canvas/Canvas2D.swift` and module `ThreeTextures`.

