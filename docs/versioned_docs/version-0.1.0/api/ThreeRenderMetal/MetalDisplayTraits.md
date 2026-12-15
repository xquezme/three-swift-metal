---
title: "MetalDisplayTraits"
sidebar_label: "MetalDisplayTraits"
description: "A snapshot of display, scaling, refresh-rate, and accessibility environment traits."
---

```swift title="Declaration"
public struct MetalDisplayTraits: Sendable, Equatable
```

A snapshot of display, scaling, refresh-rate, and accessibility environment traits.

Captures Retina/backing scale, native scale, ProMotion maximum refresh, connected display count,
current screen pixel and point dimensions, and Reduce Motion accessibility state.

```js
// Three.js reads window.devicePixelRatio and matchMedia('(prefers-reduced-motion)');
// ThreeSwift exposes the platform values together as MetalDisplayTraits.
```

```swift
let traits = MetalDisplayTraits.current
let scale = traits.pixelScale
let reduceMotion = traits.isReduceMotionEnabled
```

## Initializers

### init

```swift title="Declaration"
public init(
    pixelScale: Double = 1,
    nativeScale: Double = 1,
    maximumFramesPerSecond: Int = 60,
    displayCount: Int = 1,
    isReduceMotionEnabled: Bool = false,
    screenPixelSize: MetalPoint = MetalPoint(x: 0, y: 0),
    screenPointSize: MetalPoint = MetalPoint(x: 0, y: 0)
)
```

Creates display traits with the supplied values.

## Properties

### pixelScale

```swift title="Declaration"
public let pixelScale: Double
```

The number of logical points per pixel (Retina backing scale).

### nativeScale

```swift title="Declaration"
public let nativeScale: Double
```

The native scale of the current display.

### maximumFramesPerSecond

```swift title="Declaration"
public let maximumFramesPerSecond: Int
```

The maximum frames per second supported by the current display.

### displayCount

```swift title="Declaration"
public let displayCount: Int
```

The number of connected displays or screens.

### isReduceMotionEnabled

```swift title="Declaration"
public let isReduceMotionEnabled: Bool
```

Whether the Reduce Motion accessibility setting is enabled.

### screenPixelSize

```swift title="Declaration"
public let screenPixelSize: MetalPoint
```

The current screen size in pixels.

### screenPointSize

```swift title="Declaration"
public let screenPointSize: MetalPoint
```

The current screen size in logical points.

### current

```swift title="Declaration"
public static var current: MetalDisplayTraits
```

The current display traits gathered from the active platform screen and accessibility state.

### isProMotion

```swift title="Declaration"
public var isProMotion: Bool
```

Whether the current display supports ProMotion refresh rates of 120 Hz or higher.

### preferredFramesPerSecond

```swift title="Declaration"
public var preferredFramesPerSecond: Int
```

The preferred frame rate for rendering at the current display and motion setting.

Returns the display maximum when motion is unrestricted, or at most 60 FPS when Reduce
Motion is enabled.

Defined in `Sources/ThreeRenderMetal/MetalDisplayTraits.swift` and module `ThreeRenderMetal`.

