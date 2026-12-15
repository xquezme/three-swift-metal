---
title: "TSWMetalFrameMetricsRecorder"
sidebar_label: "TSWMetalFrameMetricsRecorder"
description: "Public class TSWMetalFrameMetricsRecorder in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalFrameMetricsRecorder: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(capacity: Int)
```

## Methods

### record

```swift title="Declaration"
@objc public func record(_ timestamp: Double)
```

### snapshot

```swift title="Declaration"
public func snapshot(completion: @escaping (TSWMetalFrameMetrics) -> Void)
```

### reset

```swift title="Declaration"
@objc public func reset()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

