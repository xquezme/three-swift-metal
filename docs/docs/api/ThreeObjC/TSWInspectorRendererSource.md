---
title: "TSWInspectorRendererSource"
sidebar_label: "TSWInspectorRendererSource"
description: "Public class TSWInspectorRendererSource in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorRendererSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### rendererName

```swift title="Declaration"
@objc public var rendererName: String
```

### backendName

```swift title="Declaration"
@objc public var backendName: String
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement?
```

### nodeFrame

```swift title="Declaration"
@objc public var nodeFrame: TSWInspectorNodeFrame
```

### hasTimestampQueryFeature

```swift title="Declaration"
@objc public var hasTimestampQueryFeature: Bool
```

### hasTimestamp

```swift title="Declaration"
@objc public var hasTimestamp: Bool
```

### trackTimestamp

```swift title="Declaration"
@objc public var trackTimestamp: Bool
```

### memoryInfo

```swift title="Declaration"
@objc public var memoryInfo: TSWInspectorMemoryInfo
```

### initializedProvider

```swift title="Declaration"
@objc public var initializedProvider: (() -> Bool)?
```

### timestampFramesProvider

```swift title="Declaration"
@objc public var timestampFramesProvider: ((TSWInspectorTimestampQuery) -> [Int])?
```

### timestampQueryProvider

```swift title="Declaration"
@objc public var timestampQueryProvider: ((String) -> Bool)?
```

### timestampValueProvider

```swift title="Declaration"
@objc public var timestampValueProvider: ((String) -> Double)?
```

### renderTargetProvider

```swift title="Declaration"
@objc public var renderTargetProvider: (() -> AnyObject?)?
```

### overdrawRenderHandler

```swift title="Declaration"
@objc public var overdrawRenderHandler: ((TSWScene, TSWCamera) -> Void)?
```

## Methods

### hasInitialized

```swift title="Declaration"
@objc(hasInitialized) public func hasInitialized() -> Bool
```

### getTimestampFrames

```swift title="Declaration"
@objc(getTimestampFrames:) public func getTimestampFrames(_ query: TSWInspectorTimestampQuery) -> [Int]
```

### hasTimestampQuery

```swift title="Declaration"
@objc(hasTimestampQuery:) public func hasTimestampQuery(_ uid: String) -> Bool
```

### getTimestamp

```swift title="Declaration"
@objc(getTimestamp:) public func getTimestamp(_ uid: String) -> Double
```

### getRenderTarget

```swift title="Declaration"
@objc(getRenderTarget) public func getRenderTarget() -> AnyObject?
```

### performOverdraw

```swift title="Declaration"
@objc(performOverdrawScene:camera:) public func performOverdraw(scene: TSWScene, camera: TSWCamera)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

