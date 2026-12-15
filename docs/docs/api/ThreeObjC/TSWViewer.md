---
title: "TSWViewer"
sidebar_label: "TSWViewer"
description: "Public class TSWViewer in ThreeObjC."
---

```swift title="Declaration"
public class TSWViewer: NSObject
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

### nodeList

```swift title="Declaration"
@objc public var nodeList: TSWList
```

### fullViewerContainer

```swift title="Declaration"
@objc public var fullViewerContainer: TSWInspectorElement
```

### scrollWrapper

```swift title="Declaration"
@objc public var scrollWrapper: TSWInspectorElement
```

### select

```swift title="Declaration"
@objc public var select: TSWInspectorElement
```

### backBtn

```swift title="Declaration"
@objc public var backBtn: TSWInspectorElement
```

### nodes

```swift title="Declaration"
@objc public var nodes: TSWItem
```

### currentDataList

```swift title="Declaration"
@objc public var currentDataList: [TSWViewerCanvasData]
```

### activeFullNodeId

```swift title="Declaration"
@objc public var activeFullNodeId: String?
```

### pendingRestoreView

```swift title="Declaration"
@objc public var pendingRestoreView: Bool
```

### splitActive

```swift title="Declaration"
@objc public var splitActive: Bool
```

### splitCanvasData

```swift title="Declaration"
@objc public var splitCanvasData: TSWViewerCanvasData?
```

### splitFullscreen

```swift title="Declaration"
@objc public var splitFullscreen: Bool
```

### splitX

```swift title="Declaration"
@objc public var splitX: Double
```

### splitOverlay

```swift title="Declaration"
@objc public var splitOverlay: TSWInspectorElement?
```

### splitLine

```swift title="Declaration"
@objc public var splitLine: TSWInspectorElement?
```

### splitCanvas

```swift title="Declaration"
@objc public var splitCanvas: TSWInspectorElement?
```

### splitCanvasTarget

```swift title="Declaration"
@objc public var splitCanvasTarget: TSWInspectorCanvasTarget?
```

### isDraggingThumbnail

```swift title="Declaration"
@objc public var isDraggingThumbnail: Bool
```

### activeSourceCanvas

```swift title="Declaration"
@objc public var activeSourceCanvas: TSWInspectorElement?
```

### onSplitChange

```swift title="Declaration"
@objc public var onSplitChange: ((Double) -> Void)?
```

### onSplitRender

```swift title="Declaration"
@objc public var onSplitRender: ((TSWInspectorCanvasTarget, TSWViewerCanvasData, Double) -> Void)?
```

### onCanvasRender

```swift title="Declaration"
@objc public var onCanvasRender: ((TSWViewerCanvasData) -> Void)?
```

### maximizedByFullscreenButton

```swift title="Declaration"
@objc public var maximizedByFullscreenButton: Bool
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

## Methods

### getFolder

```swift title="Declaration"
@objc(getFolder:) public func getFolder(_ name: String) -> TSWItem
```

### hide

```swift title="Declaration"
@objc(hide) public func hide()
```

### addNodeItem

```swift title="Declaration"
@objc(addNodeItem:) public func addNodeItem(_ canvasData: TSWViewerCanvasData) -> TSWItem
```

### setupEventForwarding

```swift title="Declaration"
@objc(setupEventForwarding:) public func setupEventForwarding(_ sourceCanvas: TSWInspectorElement)
```

### forwardEvent

```swift title="Declaration"
@objc(forwardEvent:sourceCanvas:targetCanvas:) public func forwardEvent(
    _ event: TSWInspectorEvent,
    _ sourceCanvas: TSWInspectorElement,
    _ targetCanvas: TSWInspectorElement,
)
```

### initialize

```swift title="Declaration"
@objc(initializeInspector:) public func initialize(inspector: TSWInspector)
```

### setViewMode

```swift title="Declaration"
@objc(setViewMode:) public func setViewMode(_ mode: String)
```

### showListView

```swift title="Declaration"
@objc(showListView) public func showListView()
```

### showNodeView

```swift title="Declaration"
@objc(showNodeView:) public func showNodeView(_ nodeId: String)
```

### startSplitMode

```swift title="Declaration"
@objc(startSplitMode:) public func startSplitMode(_ canvasData: TSWViewerCanvasData)
```

### stopSplitMode

```swift title="Declaration"
@objc(stopSplitMode) public func stopSplitMode()
```

### updateSplitButtonsState

```swift title="Declaration"
@objc(updateSplitButtonsState) public func updateSplitButtonsState()
```

### getCanvasDataByNode

```swift title="Declaration"
@objc(getCanvasDataByNode:node:) public func getCanvasDataByNode(
    _ renderer: TSWInspectorRendererSource,
    _ node: AnyObject,
) -> TSWViewerCanvasData
```

### update

```swift title="Declaration"
@objc(updateInspector:) public func update(inspector: TSWInspector)
```

### setActive

```swift title="Declaration"
@objc(setActive:) public func setActive(_ isActive: Bool)
```

### saveLastView

```swift title="Declaration"
@objc(saveLastView) public func saveLastView()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

