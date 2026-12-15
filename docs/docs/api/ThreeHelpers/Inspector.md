---
title: "Inspector"
sidebar_label: "Inspector"
description: "The full inspector with profiler tabs, console forwarding, and parameters."
---

```swift title="Declaration"
public final class Inspector: RendererInspector, ProfilerInspectorHost
```

The full inspector with profiler tabs, console forwarding, and parameters.

```js
const inspector = new Inspector( { nonce } );
inspector.setRenderer( renderer );
inspector.setActiveTab( inspector.performance );
```

```swift
let inspector = Inspector(options: InspectorOptions(nonce: nonce))
inspector.setRenderer(renderer)
inspector.setActiveTab(performance)
```

## Initializers

### init

```swift title="Declaration"
public init(options: InspectorOptions = InspectorOptions())
```

Creates an inspector with all built-in tabs.

## Properties

### nonce

```swift title="Declaration"
public let nonce: String?
```

The content security policy nonce.

### profiler

```swift title="Declaration"
public let profiler: Profiler
```

The profiler panel.

### performance

```swift title="Declaration"
public let performance: Performance
```

The performance tab.

### memory

```swift title="Declaration"
public let memory: Memory
```

The memory tab.

### console

```swift title="Declaration"
public let console: Console
```

The console tab.

### parameters

```swift title="Declaration"
public let parameters: Parameters
```

The parameters tab.

### viewer

```swift title="Declaration"
public let viewer: Viewer
```

The viewer tab.

### timeline

```swift title="Declaration"
public let timeline: Timeline
```

The timeline tab.

### settings

```swift title="Declaration"
public let settings: Settings
```

The settings tab.

### statsData

```swift title="Declaration"
public var statsData: [String: InspectorStatsData] = [:]
```

The aggregated statistics keyed by call identifier.

### once

```swift title="Declaration"
public var once: [String: Bool] = [:]
```

The one-time console message flags.

### extensionsData

```swift title="Declaration"
public var extensionsData: [ObjectIdentifier: Bool] = [:]
```

The initialized tab markers.

### previousConsoleFunction

```swift title="Declaration"
public var previousConsoleFunction: ConsoleFunction?
```

The console function that was active before the inspector was installed.

### displayCycle

```swift title="Declaration"
public var displayCycle: InspectorDisplayCycle = InspectorDisplayCycle()
```

The display refresh cycles.

### domElement

```swift title="Declaration"
public var domElement: InspectorElement
```

The root profiler element.

## Methods

### isVertical

```swift title="Declaration"
public func isVertical() -> Bool
```

Returns whether the panel is vertical.

### onExtension

```swift title="Declaration"
public func onExtension(name: String, _ callback: @escaping (Extension) -> Void) -> Self
```

Calls a callback when a named extension is loaded.

### hide

```swift title="Declaration"
public func hide()
```

Hides the inspector panel.

### show

```swift title="Declaration"
public func show()
```

Shows the inspector panel.

### setVisible

```swift title="Declaration"
public func setVisible(_ value: Bool) -> Self
```

Shows or hides the inspector root element.

### getVisible

```swift title="Declaration"
public func getVisible() -> Bool
```

Returns whether the inspector root element is visible.

### getSize

```swift title="Declaration"
public func getSize() -> CGSize
```

Returns the visible panel size.

### setActiveTab

```swift title="Declaration"
public func setActiveTab(_ tab: Tab) -> Self
```

Activates a tab.

### setActiveTab (2)

```swift title="Declaration"
public func setActiveTab(_ id: String) -> Self
```

Activates a tab by identifier.

### setActiveTab (3)

```swift title="Declaration"
public func setActiveTab<T: InspectorTabController>(_ controller: T) -> Self
```

Activates a tab controller.

### setHorizontalAlign

```swift title="Declaration"
public func setHorizontalAlign(_ value: String) -> Self
```

Sets the horizontal alignment of the profiler widget.

### setVerticalAlign

```swift title="Declaration"
public func setVerticalAlign(_ value: String) -> Self
```

Sets the vertical alignment of the profiler widget.

### addTab

```swift title="Declaration"
public func addTab(_ tab: Tab) -> Self
```

Adds a tab.

### addTab (2)

```swift title="Declaration"
public func addTab<T: InspectorTabController>(_ controller: T) -> Self
```

Adds a tab controller.

### removeTab

```swift title="Declaration"
public func removeTab(_ tab: Tab?) -> Self
```

Removes a tab and disposes it.

### removeTab (2)

```swift title="Declaration"
public func removeTab<T: InspectorTabController>(_ controller: T) -> Self
```

Removes a tab controller.

### setActiveExtension

```swift title="Declaration"
public func setActiveExtension(_ name: String, _ value: Bool) -> Self
```

Activates or deactivates an extension.

### resolveConsoleOnce

```swift title="Declaration"
public func resolveConsoleOnce(_ type: String, _ message: String)
```

Writes a console message once for a type and message pair.

### resolveConsole

```swift title="Declaration"
public func resolveConsole(_ type: String, _ message: String, stackTrace: InspectorStackTrace? = nil)
```

Routes a console message to the console tab and the console output.

### setRenderer

```swift title="Declaration"
public override func setRenderer(_ renderer: InspectorRendererSource?) -> Self
```

Sets the renderer and installs console forwarding.

### createParameters

```swift title="Declaration"
public func createParameters(_ name: String) -> ParametersGroup
```

Creates or shows the parameters tab group.

### getStatsData

```swift title="Declaration"
public func getStatsData(_ cid: String) -> InspectorStatsData
```

Returns or creates aggregated statistics for a call identifier.

### resolveStats

```swift title="Declaration"
public func resolveStats(_ stats: ObjectStats)
```

Resolves timing statistics for a call and its children.

### getNodes

```swift title="Declaration"
public override func getNodes() -> [Any]?
```

Returns the inspected nodes of the current frame.

### getAverageDeltaTime

```swift title="Declaration"
public func getAverageDeltaTime(
    _ statsData: InspectorStatsData,
    _ property: String,
    frames: Double? = nil,
) -> Double
```

Returns the average delta time for a statistics property.

### updateTabs

```swift title="Declaration"
public override func updateTabs()
```

Initializes and updates every tab.

### resolveFrame

```swift title="Declaration"
public override func resolveFrame(_ frame: InspectorFrame)
```

Resolves the frame totals and refreshes the displays.

### updateCycle

```swift title="Declaration"
public func updateCycle(_ cycle: InspectorCycle)
```

Advances a display refresh cycle.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the inspector and its renderer association.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

