---
title: "MetalReadback"
sidebar_label: "MetalReadback"
description: "A CPU copy of an offscreen render target in tightly packed RGBA8 pixel order."
---

```swift title="Declaration"
public struct MetalReadback: Sendable, Equatable
```

A CPU copy of an offscreen render target in tightly packed RGBA8 pixel order.

## Initializers

### init

```swift title="Declaration"
public init(width: Int, height: Int, pixels: [UInt8])
```

Creates a readback snapshot from RGBA8 pixel bytes.

## Properties

### width

```swift title="Declaration"
public let width: Int
```

The width of the image in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the image in pixels.

### pixels

```swift title="Declaration"
public let pixels: [UInt8]
```

Row-major RGBA8 bytes, four bytes per pixel, without row padding.

### bytesPerRow

```swift title="Declaration"
public var bytesPerRow: Int
```

The number of bytes in one tightly packed row.

Defined in `Sources/ThreeRenderMetal/MetalRenderer.swift` and module `ThreeRenderMetal`.

