---
title: "MetalSnapshotCapture"
sidebar_label: "MetalSnapshotCapture"
description: "Convenience entry points for capturing simple offscreen Metal frames as bitmaps."
---

```swift title="Declaration"
public enum MetalSnapshotCapture
```

Convenience entry points for capturing simple offscreen Metal frames as bitmaps.

## Methods

### captureClearColor

```swift title="Declaration"
public static func captureClearColor(
    red: Double,
    green: Double,
    blue: Double,
    alpha: Double = 1.0,
    width: Int,
    height: Int,
    device: MTLDevice? = nil,
) throws -> SnapshotBitmap
```

Renders an offscreen pass filled with a clear color and returns its RGBA8 bitmap.

Uses `MTLCreateSystemDefaultDevice()` when `device` is nil. Channel values are normalized
0...1 values passed through to the render pass clear color.

Defined in `Sources/ThreeSnapshotTesting/MetalSnapshotCapture.swift` and module `ThreeSnapshotTesting`.

