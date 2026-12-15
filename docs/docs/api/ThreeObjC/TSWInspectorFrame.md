---
title: "TSWInspectorFrame"
sidebar_label: "TSWInspectorFrame"
description: "Public class TSWInspectorFrame in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorFrame: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithFrameId:startTime:) public init(frameId: Int, startTime: Double)
```

## Properties

### frameId

```swift title="Declaration"
@objc public var frameId: Int
```

### resolvedCompute

```swift title="Declaration"
@objc public var resolvedCompute: Bool
```

### resolvedRender

```swift title="Declaration"
@objc public var resolvedRender: Bool
```

### deltaTime

```swift title="Declaration"
@objc public var deltaTime: Double
```

### startTime

```swift title="Declaration"
@objc public var startTime: Double
```

### finishTime

```swift title="Declaration"
@objc public var finishTime: Double
```

### miscellaneous

```swift title="Declaration"
@objc public var miscellaneous: Double
```

### renders

```swift title="Declaration"
@objc public var renders: [TSWRenderStats]
```

### computes

```swift title="Declaration"
@objc public var computes: [TSWComputeStats]
```

### cpu

```swift title="Declaration"
@objc public var cpu: Double
```

### gpu

```swift title="Declaration"
@objc public var gpu: Double
```

### total

```swift title="Declaration"
@objc public var total: Double
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

