---
title: "TSWRendererInspector"
sidebar_label: "TSWRendererInspector"
description: "Public class TSWRendererInspector in ThreeObjC."
---

```swift title="Declaration"
public class TSWRendererInspector: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### currentContext

```swift title="Declaration"
@objc public var currentContext: TSWInspectorStatsContainer?
```

### currentRender

```swift title="Declaration"
@objc public var currentRender: TSWRenderStats?
```

### currentCompute

```swift title="Declaration"
@objc public var currentCompute: TSWComputeStats?
```

### currentNodes

```swift title="Declaration"
@objc public var currentNodes: [Any]?
```

### lastFrame

```swift title="Declaration"
@objc public var lastFrame: TSWInspectorFrame?
```

### frames

```swift title="Declaration"
@objc public var frames: [TSWInspectorFrame]
```

### maxFrames

```swift title="Declaration"
@objc public var maxFrames: Int
```

### fps

```swift title="Declaration"
@objc public var fps: Double
```

### overdraw

```swift title="Declaration"
@objc public var overdraw: Bool
```

### isRendererInspector

```swift title="Declaration"
@objc public var isRendererInspector: Bool
```

### isAvailable

```swift title="Declaration"
@objc public var isAvailable: Bool
```

## Methods

### getParent

```swift title="Declaration"
@objc(getParent) public func getParent() -> TSWInspectorStatsContainer?
```

### begin

```swift title="Declaration"
@objc(begin) public func begin()
```

### finish

```swift title="Declaration"
@objc(finish) public func finish()
```

### getPrimaryPass

```swift title="Declaration"
@objc(getPrimaryPass) public func getPrimaryPass() -> TSWRenderStats?
```

### getFrame

```swift title="Declaration"
@objc(getFrame) public func getFrame() -> TSWInspectorFrame?
```

### getFrameById

```swift title="Declaration"
@objc(getFrameById:) public func getFrameById(_ frameId: Int) -> TSWInspectorFrame?
```

### updateTabs

```swift title="Declaration"
@objc(updateTabs) public func updateTabs()
```

### resolveFrame

```swift title="Declaration"
@objc(resolveFrame:) public func resolveFrame(_ frame: TSWInspectorFrame)
```

### addFrame

```swift title="Declaration"
@objc(addFrame:) public func addFrame(_ frame: TSWInspectorFrame)
```

### inspect

```swift title="Declaration"
@objc(inspect:) public func inspect(_ node: Any)
```

### beginCompute

```swift title="Declaration"
@objc(beginComputeUid:computeNode:) public func beginCompute(uid: String, computeNode: AnyObject?)
```

### finishCompute

```swift title="Declaration"
@objc(finishComputeUid:) public func finishCompute(uid: String)
```

### beginRender

```swift title="Declaration"
@objc(beginRenderUid:scene:camera:renderTarget:) public func beginRender(
    uid: String,
    scene: TSWScene?,
    camera: TSWCamera?,
    renderTarget: TSWRenderTarget?,
)
```

### finishRender

```swift title="Declaration"
@objc(finishRenderUid:) public func finishRender(uid: String)
```

### getNodes

```swift title="Declaration"
@objc(getNodes) public func getNodes() -> [Any]?
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

