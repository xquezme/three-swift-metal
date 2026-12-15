---
title: "TSWMetalFrameCapture"
sidebar_label: "TSWMetalFrameCapture"
description: "Public class TSWMetalFrameCapture in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalFrameCapture: NSObject
```

## Properties

### destinationGPUTrace

```swift title="Declaration"
@objc public static let destinationGPUTrace: Int = 0
```

### destinationDeveloperTools

```swift title="Declaration"
@objc public static let destinationDeveloperTools: Int = 1
```

### outputURL

```swift title="Declaration"
@objc public var outputURL: URL?
```

### isCapturing

```swift title="Declaration"
@objc public var isCapturing: Bool
```

## Methods

### start

```swift title="Declaration"
public func start(destination: Int, outputURL: URL?) throws
```

### start (2)

```swift title="Declaration"
public func start(outputURL: URL?) throws
```

### stop

```swift title="Declaration"
@objc public func stop()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

