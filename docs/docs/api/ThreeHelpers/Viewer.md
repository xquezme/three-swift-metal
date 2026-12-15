---
title: "Viewer"
sidebar_label: "Viewer"
description: "The Viewer tab with node thumbnails, fullscreen view, and split mode."
---

```swift title="Declaration"
public final class Viewer: InspectorTabBase
```

The Viewer tab with node thumbnails, fullscreen view, and split mode.

```js
const viewer = new Viewer();
viewer.showNodeView( nodeId );
```

```swift
let viewer = Viewer()
viewer.showNodeView(nodeId)
```

## Initializers

### init

```swift title="Declaration"
public init(options: TabOptions = TabOptions())
```

Creates the Viewer tab.

## Properties

### nodeList

```swift title="Declaration"
public let nodeList: List
```

The node list.

### fullViewerContainer

```swift title="Declaration"
public let fullViewerContainer: InspectorElement
```

The fullscreen container.

### scrollWrapper

```swift title="Declaration"
public let scrollWrapper: InspectorElement
```

The scroll wrapper.

### select

```swift title="Declaration"
public let select: InspectorElement
```

The view select.

### backBtn

```swift title="Declaration"
public let backBtn: InspectorElement
```

The back button.

### nodes

```swift title="Declaration"
public let nodes: Item
```

The user-defined nodes root item.

### itemLibrary

```swift title="Declaration"
public var itemLibrary: [String: Item] = [:]
```

The items keyed by node identifier.

### folderLibrary

```swift title="Declaration"
public var folderLibrary: [String: Item] = [:]
```

The folders keyed by path.

### canvasNodes

```swift title="Declaration"
public var canvasNodes: [ObjectIdentifier: ViewerCanvasData] = [:]
```

The canvas data keyed by node identity.

### currentDataList

```swift title="Declaration"
public var currentDataList: [ViewerCanvasData] = []
```

The canvas data for the current frame.

### activeFullNodeId

```swift title="Declaration"
public var activeFullNodeId: String?
```

The active fullscreen node identifier.

### pendingRestoreView

```swift title="Declaration"
public var pendingRestoreView: Bool = true
```

Whether the saved view must be restored.

### splitActive

```swift title="Declaration"
public var splitActive: Bool = false
```

Whether split mode is active.

### splitCanvasData

```swift title="Declaration"
public var splitCanvasData: ViewerCanvasData?
```

The split canvas data.

### splitFullscreen

```swift title="Declaration"
public var splitFullscreen: Bool = false
```

Whether split mode shows a fullscreen view.

### splitX

```swift title="Declaration"
public var splitX: Double = 0.5
```

The split position in the range 0 to 1.

### splitOverlay

```swift title="Declaration"
public var splitOverlay: InspectorElement?
```

The split overlay element.

### splitLine

```swift title="Declaration"
public var splitLine: InspectorElement?
```

The split divider line.

### splitCanvas

```swift title="Declaration"
public var splitCanvas: InspectorElement?
```

The split canvas element.

### splitCanvasTarget

```swift title="Declaration"
public var splitCanvasTarget: InspectorCanvasTarget?
```

The split canvas target.

### isDraggingThumbnail

```swift title="Declaration"
public var isDraggingThumbnail: Bool = false
```

Whether a thumbnail drag is active.

### activeSourceCanvas

```swift title="Declaration"
public var activeSourceCanvas: InspectorElement?
```

The active source canvas during a thumbnail drag.

### activePointerIds

```swift title="Declaration"
public var activePointerIds: Set<Int> = []
```

The active pointer identifiers.

### onSplitChange

```swift title="Declaration"
public var onSplitChange: ((Double) -> Void)?
```

A callback invoked when the split position changes.

### onSplitRender

```swift title="Declaration"
public var onSplitRender: ((InspectorCanvasTarget, ViewerCanvasData, Double) -> Void)?
```

A callback invoked to render the split canvas.

### onCanvasRender

```swift title="Declaration"
public var onCanvasRender: ((ViewerCanvasData) -> Void)?
```

A callback invoked to render a node canvas.

### maximizedByFullscreenButton

```swift title="Declaration"
public var maximizedByFullscreenButton: Bool = false
```

Whether a fullscreen button maximized the profiler.

### isActive

```swift title="Declaration"
public override var isActive: Bool
```

Whether the tab is active or split mode is active.

## Methods

### getFolder

```swift title="Declaration"
public func getFolder(_ name: String) -> Item
```

Returns or creates a folder item.

### hide

```swift title="Declaration"
public override func hide()
```

Hides the tab and stops split mode.

### addNodeItem

```swift title="Declaration"
public func addNodeItem(_ canvasData: ViewerCanvasData) -> Item
```

Adds a node row with a canvas wrapper and view buttons.

### setupEventForwarding

```swift title="Declaration"
public func setupEventForwarding(_ sourceCanvas: InspectorElement)
```

Forwards pointer, wheel, and click events from a thumbnail canvas.

### forwardEvent

```swift title="Declaration"
public func forwardEvent(
    _ event: InspectorEvent,
    _ sourceCanvas: InspectorElement,
    _ targetCanvas: InspectorElement,
)
```

Projects an event from a source canvas to a target canvas.

### initialize

```swift title="Declaration"
public override func initialize(inspector: Inspector)
```

Initializes the tab for an inspector.

### setViewMode

```swift title="Declaration"
public func setViewMode(_ mode: String)
```

Sets the list view mode.

### showListView

```swift title="Declaration"
public func showListView()
```

Shows the list view and returns the active canvas to its wrapper.

### showNodeView

```swift title="Declaration"
public func showNodeView(_ nodeId: String)
```

Shows a node in the fullscreen container.

### startSplitMode

```swift title="Declaration"
public func startSplitMode(_ canvasData: ViewerCanvasData)
```

Starts the split comparison mode.

### stopSplitMode

```swift title="Declaration"
public func stopSplitMode()
```

Stops the split comparison mode.

### updateSplitButtonsState

```swift title="Declaration"
public func updateSplitButtonsState()
```

Updates the split and fullscreen button states.

### getCanvasDataByNode

```swift title="Declaration"
public func getCanvasDataByNode(_ renderer: InspectorRendererSource, _ node: AnyObject) -> ViewerCanvasData
```

Returns the canvas data for an inspected node.

### update

```swift title="Declaration"
public override func update(inspector: Inspector)
```

Updates the node list, fullscreen canvas, and split view.

### setActive

```swift title="Declaration"
public override func setActive(_ isActive: Bool)
```

Sets the active state.

### saveLastView

```swift title="Declaration"
public func saveLastView()
```

Saves the current view selection.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases viewer resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

