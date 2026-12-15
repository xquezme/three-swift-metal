---
title: "Pass"
sidebar_label: "Pass"
description: "Base class for all post-processing passes."
---

```swift title="Declaration"
open class Pass
```

Base class for all post-processing passes.

A pass reads from the composer's read buffer, writes its result to the write buffer or the
canvas, and tells the composer through `needsSwap` whether the buffers should be exchanged.
Subclasses override `render(renderer:writeBuffer:readBuffer:deltaTime:maskActive:)`,
`setSize(width:height:)`, and `dispose()`.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a pass with the default settings.

## Properties

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether the pass is processed by the composer. Defaults to `true`.

### needsSwap

```swift title="Declaration"
public var needsSwap: Bool = true
```

Whether the pass asks the composer to swap the read and write buffers after rendering.
Defaults to `true`.

### clear

```swift title="Declaration"
public var clear: Bool = false
```

Whether the pass clears its destination before rendering. Defaults to `false`.

### renderToScreen

```swift title="Declaration"
public var renderToScreen: Bool = false
```

Whether the pass renders its result to the canvas instead of an internal buffer.

The composer sets this property before each render; the last enabled pass in the chain
renders to the canvas when the composer's `renderToScreen` is `true`.

## Methods

### setSize

```swift title="Declaration"
open func setSize(width: Int, height: Int)
```

Sets the size of the pass in pixels.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### render

```swift title="Declaration"
open func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

Runs the pass.

- Parameters:
  - renderer: The renderer executing the pass chain.
  - writeBuffer: The buffer a swap-enabled pass writes its result into.
  - readBuffer: The buffer holding the result of the previous pass.
  - deltaTime: The elapsed time in seconds since the previous frame.
  - maskActive: Whether a mask is currently active.

### dispose

```swift title="Declaration"
open func dispose()
```

Releases the GPU resources owned by the pass.

Defined in `Sources/ThreePostprocessing/Core/Pass.swift` and module `ThreePostprocessing`.

