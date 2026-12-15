---
title: "Timeline"
sidebar_label: "Timeline"
description: "The Timeline tab with recording, a frame graph, and JSON export."
---

```swift title="Declaration"
public final class Timeline: InspectorTabBase
```

The Timeline tab with recording, a frame graph, and JSON export.

```js
const timeline = new Timeline();
timeline.startRecording();
timeline.stopRecording();
```

```swift
let timeline = Timeline()
timeline.startRecording()
timeline.stopRecording()
```

## Initializers

### init

```swift title="Declaration"
public init(options: TabOptions = TabOptions())
```

Creates the Timeline tab.

## Properties

### graph

```swift title="Declaration"
public let graph: Graph
```

The frame graph.

### recordButton

```swift title="Declaration"
public let recordButton: InspectorElement
```

The record button.

### clearButton

```swift title="Declaration"
public let clearButton: InspectorElement
```

The clear button.

### viewModeSelect

```swift title="Declaration"
public let viewModeSelect: InspectorElement
```

The view mode select.

### recordRefreshButton

```swift title="Declaration"
public let recordRefreshButton: InspectorElement
```

The refresh and record button.

### exportButton

```swift title="Declaration"
public let exportButton: InspectorElement
```

The export button.

### frameInfo

```swift title="Declaration"
public let frameInfo: InspectorElement
```

The frame information label.

### graphSlider

```swift title="Declaration"
public let graphSlider: InspectorElement
```

The graph slider element.

### hoverIndicator

```swift title="Declaration"
public let hoverIndicator: InspectorElement
```

The hover indicator.

### playhead

```swift title="Declaration"
public let playhead: InspectorElement
```

The playhead indicator.

### timelineContent

```swift title="Declaration"
public let timelineContent: InspectorElement
```

The timeline content element.

### isRecording

```swift title="Declaration"
public var isRecording: Bool = false
```

Whether recording is active.

### frames

```swift title="Declaration"
public var frames: [TimelineFrame] = []
```

The recorded frames.

### currentFrame

```swift title="Declaration"
public var currentFrame: TimelineFrame?
```

The current frame.

### isHierarchicalView

```swift title="Declaration"
public var isHierarchicalView: Bool = true
```

Whether the hierarchical view is selected.

### baseTriangles

```swift title="Declaration"
public var baseTriangles: Int = 0
```

The base triangle count.

### activeBlocks

```swift title="Declaration"
public var activeBlocks: [String: InspectorElement] = [:]
```

The active timeline blocks.

### selectedFrameIndex

```swift title="Declaration"
public var selectedFrameIndex: Int = -1
```

The selected frame index.

### fixedScreenX

```swift title="Declaration"
public var fixedScreenX: Double = 0
```

The fixed screen x position.

### isTrackingLatest

```swift title="Declaration"
public var isTrackingLatest: Bool = true
```

Whether the latest frame is tracked.

### isManualScrubbing

```swift title="Declaration"
public var isManualScrubbing: Bool = false
```

Whether manual scrubbing is active.

### renderer

```swift title="Declaration"
public weak var renderer: InspectorRendererSource?
```

The renderer that the tab observes.

## Methods

### initialize

```swift title="Declaration"
public override func initialize(inspector: Inspector)
```

Initializes the tab for an inspector.

### setActive

```swift title="Declaration"
public override func setActive(_ isActive: Bool)
```

Updates the active state.

### buildHeader

```swift title="Declaration"
public func buildHeader()
```

Builds the toolbar.

### buildUI

```swift title="Declaration"
public func buildUI()
```

Builds the graph slider and timeline track.

### setRenderer

```swift title="Declaration"
public func setRenderer(_ renderer: InspectorRendererSource?)
```

Sets the renderer and restores a pending recording state.

### toggleRecording

```swift title="Declaration"
public func toggleRecording()
```

Toggles recording.

### startRecording

```swift title="Declaration"
public func startRecording()
```

Starts recording frames.

### stopRecording

```swift title="Declaration"
public func stopRecording()
```

Stops recording frames.

### update

```swift title="Declaration"
public override func update(inspector: Inspector)
```

Records new inspector frames while recording.

### clear

```swift title="Declaration"
public func clear()
```

Clears all recorded frames and the timeline UI.

### exportData

```swift title="Declaration"
public func exportData() -> String?
```

Exports the recorded frames as pretty-printed JSON.

### getColorForMethod

```swift title="Declaration"
public func getColorForMethod(_ method: String) -> String
```

Returns the color for a call method.

### getColorForCall

```swift title="Declaration"
public func getColorForCall(_ call: TimelineCall) -> String
```

Returns the block color for a call.

### renderSlider

```swift title="Declaration"
public func renderSlider()
```

Rebuilds the graph from the recorded frames and selects a frame.

### selectFrame

```swift title="Declaration"
public func selectFrame(_ index: Int)
```

Selects a recorded frame.

### clearActiveBlocks

```swift title="Declaration"
public func clearActiveBlocks()
```

Clears the active timeline blocks.

### updateVisibleBlocks

```swift title="Declaration"
public func updateVisibleBlocks()
```

Updates the visibility of active blocks.

### createBlock

```swift title="Declaration"
public func createBlock(_ call: TimelineCall) -> InspectorElement
```

Creates a block element for a call.

### renderTimelineTrack

```swift title="Declaration"
public func renderTimelineTrack(_ frame: TimelineFrame)
```

Renders the call track for a frame.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases timeline resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

