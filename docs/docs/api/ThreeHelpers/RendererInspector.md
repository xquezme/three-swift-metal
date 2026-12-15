---
title: "RendererInspector"
sidebar_label: "RendererInspector"
description: "Inspects renderer frames, calls, timestamps, and memory data."
---

```swift title="Declaration"
open class RendererInspector: InspectorBase
```

Inspects renderer frames, calls, timestamps, and memory data.

```js
const inspector = new RendererInspector();
inspector.begin();
inspector.beginRender( 'scene:f1', scene, camera, null );
inspector.finishRender();
inspector.finish();
```

```swift
let inspector = RendererInspector()
inspector.begin()
inspector.beginRender(uid: "scene:f1", scene: scene, camera: camera, renderTarget: nil)
inspector.finishRender()
inspector.finish()
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

Creates a renderer inspector.

## Properties

### currentContext

```swift title="Declaration"
public var currentContext: InspectorStatsContainer?
```

The current statistics container.

### currentRender

```swift title="Declaration"
public var currentRender: RenderStats?
```

The current render call.

### currentCompute

```swift title="Declaration"
public var currentCompute: ComputeStats?
```

The current compute call.

### currentNodes

```swift title="Declaration"
public var currentNodes: [Any]?
```

The nodes inspected in the current frame.

### lastFrame

```swift title="Declaration"
public var lastFrame: InspectorFrame?
```

The last finished frame.

### frames

```swift title="Declaration"
public var frames: [InspectorFrame] = []
```

The stored frames.

### framesLib

```swift title="Declaration"
public var framesLib: [Int: InspectorFrame] = [:]
```

The frames keyed by frame identifier.

### maxFrames

```swift title="Declaration"
public var maxFrames: Int = 512
```

The maximum number of stored frames.

### fps

```swift title="Declaration"
public var fps: Double = 0
```

The measured frames per second.

### overdraw

```swift title="Declaration"
public var overdraw: Bool = false
```

Whether the overdraw mode is enabled.

### isRendererInspector

```swift title="Declaration"
public let isRendererInspector: Bool = true
```

The flag that identifies renderer inspectors.

### isAvailable

```swift title="Declaration"
public var isAvailable: Bool
```

Whether a renderer is associated with this inspector.

## Methods

### getParent

```swift title="Declaration"
public func getParent() -> InspectorStatsContainer?
```

Returns the current context or frame.

### begin

```swift title="Declaration"
open override func begin()
```

Begins a new frame.

### finish

```swift title="Declaration"
open override func finish()
```

Finishes the current frame.

### getPrimaryPass

```swift title="Declaration"
public func getPrimaryPass() -> RenderStats?
```

Returns the primary scene render of the frame.

### getFrame

```swift title="Declaration"
public func getFrame() -> InspectorFrame?
```

Returns the current frame, or the last finished frame.

### getFrameById

```swift title="Declaration"
public func getFrameById(_ frameId: Int) -> InspectorFrame?
```

Returns a stored frame by identifier.

### updateTabs

```swift title="Declaration"
open func updateTabs()
```

Updates inspector tabs.

### resolveFrame

```swift title="Declaration"
open func resolveFrame(_ frame: InspectorFrame)
```

Resolves the timing data for a frame.

### resolveTimestamp

```swift title="Declaration"
public func resolveTimestamp() async
```

Resolves pending timestamp queries.

### addFrame

```swift title="Declaration"
public func addFrame(_ frame: InspectorFrame)
```

Adds a frame to the history.

### inspect

```swift title="Declaration"
open override func inspect(_ node: Any)
```

Records an inspected node for the current frame.

### beginCompute

```swift title="Declaration"
open override func beginCompute(uid: String, computeNode: AnyObject? = nil)
```

Begins a compute call.

### finishCompute

```swift title="Declaration"
open override func finishCompute(uid: String = "")
```

Finishes the current compute call.

### beginRender

```swift title="Declaration"
open override func beginRender(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?)
```

Begins a render call.

### finishRender

```swift title="Declaration"
open override func finishRender(uid: String = "")
```

Finishes the current render call.

### getNodes

```swift title="Declaration"
public func getNodes() -> [Any]?
```

Returns the inspected nodes.

### dispose

```swift title="Declaration"
open override func dispose()
```

Releases inspector resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

