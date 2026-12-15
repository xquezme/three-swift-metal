---
title: "TSWPerformance"
sidebar_label: "TSWPerformance"
description: "Public class TSWPerformance in ThreeObjC."
---

```swift title="Declaration"
public class TSWPerformance: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWTabOptions)
```

## Properties

### graph

```swift title="Declaration"
@objc public var graph: TSWGraph
```

### frameStats

```swift title="Declaration"
@objc public var frameStats: TSWItem
```

### graphStats

```swift title="Declaration"
@objc public var graphStats: TSWItem
```

### miscellaneous

```swift title="Declaration"
@objc public var miscellaneous: TSWItem
```

### graphFpsCounter

```swift title="Declaration"
@objc public var graphFpsCounter: TSWInspectorValueSpan
```

## Methods

### resolveStats

```swift title="Declaration"
@objc(resolveStats:stats:budget:) public func resolveStats(
    _ inspector: TSWInspector,
    _ stats: TSWObjectStats,
    _ budget: Double,
)
```

### updateGraph

```swift title="Declaration"
@objc(updateGraph:frame:) public func updateGraph(_ inspector: TSWInspector, _ frame: TSWInspectorFrame?)
```

### addNotInUse

```swift title="Declaration"
@objc(addNotInUse:item:) public func addNotInUse(_ cid: String, _ item: TSWItem)
```

### updateNotInUse

```swift title="Declaration"
@objc(updateNotInUse:) public func updateNotInUse(_ cid: String)
```

### updateText

```swift title="Declaration"
@objc(updateText:frame:) public func updateText(_ inspector: TSWInspector, _ frame: TSWInspectorFrame)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

