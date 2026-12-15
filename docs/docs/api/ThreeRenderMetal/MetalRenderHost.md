---
title: "MetalRenderHost"
sidebar_label: "MetalRenderHost"
description: "A Metal render host that drives a PlatformMetalView, a MetalRenderer, and app lifecycle events."
---

```swift title="Declaration"
public final class MetalRenderHost
```

A Metal render host that drives a `PlatformMetalView`, a `MetalRenderer`, and app lifecycle events.

Start the host with `start()` to enable frame display and lifecycle observation, then stop it
with `stop()` or `dispose()`. Lifecycle changes automatically pause rendering while inactive
or in the background and resume it when the app becomes active.

## Initializers

### init

```swift title="Declaration"
public init(
    view: PlatformMetalView,
    parameters: MetalRenderer.Parameters = MetalRenderer.Parameters(antialias: true),
    lifecycle: MetalAppLifecycle? = nil,
) throws
```

Creates a render host for the supplied platform view.

## Properties

### view

```swift title="Declaration"
public let view: PlatformMetalView
```

The managed platform view.

### canvas

```swift title="Declaration"
public let canvas: MTKViewCanvas
```

The canvas bridging the view to the renderer.

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

The renderer drawing into the view.

### lifecycle

```swift title="Declaration"
public let lifecycle: MetalAppLifecycle
```

The application lifecycle monitor driving pause and resume behavior.

### scene

```swift title="Declaration"
public var scene: Scene?
```

The scene rendered each frame, if set.

### camera

```swift title="Declaration"
public var camera: Camera?
```

The camera used to render the scene each frame, if set.

### onFrame

```swift title="Declaration"
public var onFrame: ((CFTimeInterval) -> Void)?
```

An optional callback invoked on the main actor once per frame with the frame timestamp.

### frameMetrics

```swift title="Declaration"
public let frameMetrics: MetalFrameMetricsRecorder
```

The actor recording frame timing information for this host.

### onMemoryWarning

```swift title="Declaration"
public var onMemoryWarning: (() -> Void)?
```

An optional callback invoked when a memory warning should release disposable resources.

### onDisplayConfigurationChange

```swift title="Declaration"
public var onDisplayConfigurationChange: (() -> Void)?
```

An optional callback invoked when screen parameters or orientation changes.

### onDisplayTraitsChange

```swift title="Declaration"
public var onDisplayTraitsChange: ((MetalDisplayTraits) -> Void)?
```

An optional callback invoked when display traits change.

### onReduceMotionChange

```swift title="Declaration"
public var onReduceMotionChange: ((Bool) -> Void)?
```

An optional callback invoked when the Reduce Motion accessibility setting changes.

### displayTraits

```swift title="Declaration"
public private(set) var displayTraits: MetalDisplayTraits
```

The latest display traits observed by the host.

### isStarted

```swift title="Declaration"
public private(set) var isStarted = false
```

Whether frame drawing is currently enabled.

## Methods

### start

```swift title="Declaration"
public func start()
```

Starts frame display and lifecycle observation.

### stop

```swift title="Declaration"
public func stop()
```

Stops frame display and cancels lifecycle observation.

### dispose

```swift title="Declaration"
public func dispose()
```

Stops rendering, cancels observation, stops lifecycle notifications, and releases Metal caches.

### mtkView

```swift title="Declaration"
public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)
```

Keeps the drawable size under MetalKit control; the renderer reads the canvas size each frame.

### draw

```swift title="Declaration"
public func draw(in view: MTKView)
```

Renders the current scene and camera into the view's drawable.

### metricsSnapshot

```swift title="Declaration"
public func metricsSnapshot() async -> MetalFrameMetrics
```

Returns the current frame timing statistics.

Defined in `Sources/ThreeRenderMetal/Platform/MetalPlatformView.swift` and module `ThreeRenderMetal`.

