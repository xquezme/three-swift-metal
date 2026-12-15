---
title: "TSWTimeline"
sidebar_label: "TSWTimeline"
description: "Public class TSWTimeline in ThreeObjC."
---

```swift title="Declaration"
public class TSWTimeline: NSObject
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

### recordButton

```swift title="Declaration"
@objc public var recordButton: TSWInspectorElement
```

### clearButton

```swift title="Declaration"
@objc public var clearButton: TSWInspectorElement
```

### viewModeSelect

```swift title="Declaration"
@objc public var viewModeSelect: TSWInspectorElement
```

### recordRefreshButton

```swift title="Declaration"
@objc public var recordRefreshButton: TSWInspectorElement
```

### exportButton

```swift title="Declaration"
@objc public var exportButton: TSWInspectorElement
```

### frameInfo

```swift title="Declaration"
@objc public var frameInfo: TSWInspectorElement
```

### graphSlider

```swift title="Declaration"
@objc public var graphSlider: TSWInspectorElement
```

### hoverIndicator

```swift title="Declaration"
@objc public var hoverIndicator: TSWInspectorElement
```

### playhead

```swift title="Declaration"
@objc public var playhead: TSWInspectorElement
```

### timelineContent

```swift title="Declaration"
@objc public var timelineContent: TSWInspectorElement
```

### isRecording

```swift title="Declaration"
@objc public var isRecording: Bool
```

### frames

```swift title="Declaration"
@objc public var frames: [TSWTimelineFrame]
```

### currentFrame

```swift title="Declaration"
@objc public var currentFrame: TSWTimelineFrame?
```

### isHierarchicalView

```swift title="Declaration"
@objc public var isHierarchicalView: Bool
```

### baseTriangles

```swift title="Declaration"
@objc public var baseTriangles: Int
```

### selectedFrameIndex

```swift title="Declaration"
@objc public var selectedFrameIndex: Int
```

### fixedScreenX

```swift title="Declaration"
@objc public var fixedScreenX: Double
```

### isTrackingLatest

```swift title="Declaration"
@objc public var isTrackingLatest: Bool
```

### isManualScrubbing

```swift title="Declaration"
@objc public var isManualScrubbing: Bool
```

### renderer

```swift title="Declaration"
@objc public var renderer: TSWInspectorRendererSource?
```

## Methods

### initialize

```swift title="Declaration"
@objc(initializeInspector:) public func initialize(inspector: TSWInspector)
```

### setActive

```swift title="Declaration"
@objc(setActive:) public func setActive(_ isActive: Bool)
```

### buildHeader

```swift title="Declaration"
@objc(buildHeader) public func buildHeader()
```

### buildUI

```swift title="Declaration"
@objc(buildUI) public func buildUI()
```

### setRenderer

```swift title="Declaration"
@objc(setRenderer2:) public func setRenderer(_ renderer: TSWInspectorRendererSource?)
```

### toggleRecording

```swift title="Declaration"
@objc(toggleRecording) public func toggleRecording()
```

### startRecording

```swift title="Declaration"
@objc(startRecording) public func startRecording()
```

### stopRecording

```swift title="Declaration"
@objc(stopRecording) public func stopRecording()
```

### update

```swift title="Declaration"
@objc(updateInspector:) public func update(inspector: TSWInspector)
```

### clear

```swift title="Declaration"
@objc(clear) public func clear()
```

### exportData

```swift title="Declaration"
@objc(exportData) public func exportData() -> String?
```

### getColorForMethod

```swift title="Declaration"
@objc(getColorForMethod:) public func getColorForMethod(_ method: String) -> String
```

### getColorForCall

```swift title="Declaration"
@objc(getColorForCall:) public func getColorForCall(_ call: TSWTimelineCall) -> String
```

### renderSlider

```swift title="Declaration"
@objc(renderSlider) public func renderSlider()
```

### selectFrame

```swift title="Declaration"
@objc(selectFrame:) public func selectFrame(_ index: Int)
```

### clearActiveBlocks

```swift title="Declaration"
@objc(clearActiveBlocks) public func clearActiveBlocks()
```

### updateVisibleBlocks

```swift title="Declaration"
@objc(updateVisibleBlocks) public func updateVisibleBlocks()
```

### createBlock

```swift title="Declaration"
@objc(createBlock:) public func createBlock(_ call: TSWTimelineCall) -> TSWInspectorElement
```

### renderTimelineTrack

```swift title="Declaration"
@objc(renderTimelineTrack:) public func renderTimelineTrack(_ frame: TSWTimelineFrame)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

