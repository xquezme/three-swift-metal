---
title: "MetalRenderError"
sidebar_label: "MetalRenderError"
description: "Errors raised while creating Metal resources or executing renderer work."
---

```swift title="Declaration"
public enum MetalRenderError: Error, CustomStringConvertible, Sendable
```

Errors raised while creating Metal resources or executing renderer work.

## Enumeration Cases

### noDevice

```swift title="Declaration"
case noDevice
```

No Metal device is available on this system.

### shaderCompilation

```swift title="Declaration"
case shaderCompilation(String)
```

Shader source failed to compile, with material, defines, and compiler diagnostics.

### textureCreation

```swift title="Declaration"
case textureCreation
```

A texture could not be created.

### bufferCreation

```swift title="Declaration"
case bufferCreation
```

A buffer could not be created.

### pipelineCreation

```swift title="Declaration"
case pipelineCreation(String)
```

A render pipeline state could not be created, with the material and diagnostics.

### commandBuffer

```swift title="Declaration"
case commandBuffer
```

A command buffer could not be created or did not complete.

### renderPass

```swift title="Declaration"
case renderPass
```

A render pass descriptor could not be created for the current canvas.

### readbackFailed

```swift title="Declaration"
case readbackFailed
```

Pixel data could not be read back from a render target.

### invalidRenderTarget

```swift title="Declaration"
case invalidRenderTarget(String)
```

A render target was requested with invalid dimensions, formats, or Metal device.

## Properties

### description

```swift title="Declaration"
public var description: String
```

The localized error description.

Defined in `Sources/ThreeRenderMetal/Resources/MetalContext.swift` and module `ThreeRenderMetal`.

