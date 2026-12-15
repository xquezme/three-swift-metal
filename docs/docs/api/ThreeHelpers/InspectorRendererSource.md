---
title: "InspectorRendererSource"
sidebar_label: "InspectorRendererSource"
description: "The renderer operations that the inspector observes."
---

```swift title="Declaration"
public final class InspectorRendererSource
```

The renderer operations that the inspector observes.

The inspector does not own rendering. It reads counters, timing, and
timestamp data through this model and calls the overdraw hook when needed.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a renderer observation model.

## Properties

### rendererName

```swift title="Declaration"
public var rendererName: String = "THREE.WebGPURenderer"
/// The backend name shown in the console sign-in line.
```

The renderer name shown in the console sign-in line.

### backendName

```swift title="Declaration"
public var backendName: String = "Metal"
/// The renderer canvas model. The inspector attaches beside its parent.
```

### domElement

```swift title="Declaration"
public var domElement: InspectorElement?
```

### nodeFrame

```swift title="Declaration"
public var nodeFrame: InspectorNodeFrame = InspectorNodeFrame()
```

The current node frame.

### hasTimestampQueryFeature

```swift title="Declaration"
public var hasTimestampQueryFeature: Bool = false
```

Whether timestamp queries are supported.

### hasTimestamp

```swift title="Declaration"
public var hasTimestamp: Bool = false
```

Whether the backend provides resolved timestamps.

### trackTimestamp

```swift title="Declaration"
public var trackTimestamp: Bool = false
```

Whether the backend records timestamps.

### memoryInfo

```swift title="Declaration"
public var memoryInfo: InspectorMemoryInfo = InspectorMemoryInfo()
```

The current memory counters.

### initializedProvider

```swift title="Declaration"
public var initializedProvider: (() -> Bool)?
```

Returns whether the renderer is initialized.

### initializeHandler

```swift title="Declaration"
public var initializeHandler: (() async -> Void)?
```

Initializes the renderer.

### nextFrameHandler

```swift title="Declaration"
public var nextFrameHandler: (() async -> Void)?
```

Waits until the next animation frame.

### resolveTimestampsHandler

```swift title="Declaration"
public var resolveTimestampsHandler: ((InspectorTimestampQuery) async -> Void)?
```

Resolves timestamp queries for a category.

### timestampFramesProvider

```swift title="Declaration"
public var timestampFramesProvider: ((InspectorTimestampQuery) -> [Int])?
```

Returns the frame identifiers with timestamps for a category.

### timestampQueryProvider

```swift title="Declaration"
public var timestampQueryProvider: ((String) -> Bool)?
```

Returns whether a timestamp query exists for an identifier.

### timestampValueProvider

```swift title="Declaration"
public var timestampValueProvider: ((String) -> Double)?
```

Returns a timestamp value in milliseconds for an identifier.

### renderTargetProvider

```swift title="Declaration"
public var renderTargetProvider: (() -> AnyObject?)?
```

Returns the active render target, or nil for the screen.

### overdrawRenderHandler

```swift title="Declaration"
public var overdrawRenderHandler: ((Scene, Camera) -> Void)?
```

Renders one overdraw pass for a scene and camera.

## Methods

### hasInitialized

```swift title="Declaration"
public func hasInitialized() -> Bool
```

Returns whether the renderer is initialized.

### initialize

```swift title="Declaration"
public func initialize() async
```

Initializes the renderer.

### awaitNextFrame

```swift title="Declaration"
public func awaitNextFrame() async
```

Waits until the next frame.

### resolveTimestampsAsync

```swift title="Declaration"
public func resolveTimestampsAsync(_ query: InspectorTimestampQuery) async
```

Resolves timestamp queries for a category.

### getTimestampFrames

```swift title="Declaration"
public func getTimestampFrames(_ query: InspectorTimestampQuery) -> [Int]
```

Returns the frame identifiers with timestamps for a category.

### hasTimestampQuery

```swift title="Declaration"
public func hasTimestampQuery(_ uid: String) -> Bool
```

Returns whether a timestamp query exists for an identifier.

### getTimestamp

```swift title="Declaration"
public func getTimestamp(_ uid: String) -> Double
```

Returns a timestamp value in milliseconds for an identifier.

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> AnyObject?
```

Returns the active render target, or nil for the screen.

### performOverdraw

```swift title="Declaration"
public func performOverdraw(scene: Scene, camera: Camera)
```

Renders one overdraw pass for a scene and camera.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

