---
title: "TSWInspector"
sidebar_label: "TSWInspector"
description: "Public class TSWInspector in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspector: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWInspectorOptions)
```

## Properties

### nonce

```swift title="Declaration"
@objc public var nonce: String?
```

### profiler

```swift title="Declaration"
@objc public var profiler: TSWProfiler
```

### performance

```swift title="Declaration"
@objc public var performance: TSWPerformance
```

### memory

```swift title="Declaration"
@objc public var memory: TSWMemory
```

### console

```swift title="Declaration"
@objc public var console: TSWConsole
```

### parameters

```swift title="Declaration"
@objc public var parameters: TSWParameters
```

### viewer

```swift title="Declaration"
@objc public var viewer: TSWViewer
```

### timeline

```swift title="Declaration"
@objc public var timeline: TSWTimeline
```

### settings

```swift title="Declaration"
@objc public var settings: TSWSettings
```

### once

```swift title="Declaration"
@objc public var once: [String: Bool]
```

### displayCycle

```swift title="Declaration"
@objc public var displayCycle: TSWInspectorDisplayCycle
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

## Methods

### isVertical

```swift title="Declaration"
@objc(isVertical) public func isVertical() -> Bool
```

### onExtension

```swift title="Declaration"
@objc(onExtensionName:callback:) @discardableResult public func onExtension(
    name: String,
    _ callback: @escaping (TSWExtension) -> Void,
) -> TSWInspector
```

### hide

```swift title="Declaration"
@objc(hide) public func hide()
```

### show

```swift title="Declaration"
@objc(show) public func show()
```

### setVisible

```swift title="Declaration"
@objc(setVisible:) @discardableResult public func setVisible(_ value: Bool) -> TSWInspector
```

### getVisible

```swift title="Declaration"
@objc(getVisible) public func getVisible() -> Bool
```

### getSize

```swift title="Declaration"
@objc(getSize) public func getSize() -> CGSize
```

### setActiveTab

```swift title="Declaration"
@objc(setActiveTab:) @discardableResult public func setActiveTab(_ tab: TSWTab) -> TSWInspector
```

### setActiveTab (2)

```swift title="Declaration"
@objc(setActiveTab2:) @discardableResult public func setActiveTab(_ id: String) -> TSWInspector
```

### setHorizontalAlign

```swift title="Declaration"
@objc(setHorizontalAlign:) @discardableResult public func setHorizontalAlign(_ value: String) -> TSWInspector
```

### setVerticalAlign

```swift title="Declaration"
@objc(setVerticalAlign:) @discardableResult public func setVerticalAlign(_ value: String) -> TSWInspector
```

### addTab

```swift title="Declaration"
@objc(addTab:) @discardableResult public func addTab(_ tab: TSWTab) -> TSWInspector
```

### removeTab

```swift title="Declaration"
@objc(removeTab:) @discardableResult public func removeTab(_ tab: TSWTab?) -> TSWInspector
```

### setActiveExtension

```swift title="Declaration"
@objc(setActiveExtension:value:) @discardableResult public func setActiveExtension(
    _ name: String,
    _ value: Bool,
) -> TSWInspector
```

### resolveConsoleOnce

```swift title="Declaration"
@objc(resolveConsoleOnce:message:) public func resolveConsoleOnce(_ type: String, _ message: String)
```

### resolveConsole

```swift title="Declaration"
@objc(resolveConsole:message:stackTrace:) public func resolveConsole(
    _ type: String,
    _ message: String,
    stackTrace: TSWInspectorStackTrace?,
)
```

### setRenderer

```swift title="Declaration"
@objc(setRenderer:) @discardableResult public func setRenderer(
    _ renderer: TSWInspectorRendererSource?
) -> TSWInspector
```

### createParameters

```swift title="Declaration"
@objc(createParameters:) public func createParameters(_ name: String) -> TSWParametersGroup
```

### getStatsData

```swift title="Declaration"
@objc(getStatsData:) public func getStatsData(_ cid: String) -> TSWInspectorStatsData
```

### resolveStats

```swift title="Declaration"
@objc(resolveStats:) public func resolveStats(_ stats: TSWObjectStats)
```

### getNodes

```swift title="Declaration"
@objc(getNodes) public func getNodes() -> [Any]?
```

### getAverageDeltaTime

```swift title="Declaration"
@objc(getAverageDeltaTime:property:frames:) public func getAverageDeltaTime(
    _ statsData: TSWInspectorStatsData,
    _ property: String,
    frames: NSNumber?,
) -> Double
```

### updateTabs

```swift title="Declaration"
@objc(updateTabs) public func updateTabs()
```

### resolveFrame

```swift title="Declaration"
@objc(resolveFrame:) public func resolveFrame(_ frame: TSWInspectorFrame)
```

### updateCycle

```swift title="Declaration"
@objc(updateCycle:) public func updateCycle(_ cycle: TSWInspectorCycle)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

