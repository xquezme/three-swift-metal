---
title: "TSWProfiler"
sidebar_label: "TSWProfiler"
description: "Public class TSWProfiler in ThreeObjC."
---

```swift title="Declaration"
public class TSWProfiler: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithInspector:options:) public init(inspector: AnyObject?, options: TSWProfilerOptions)
```

## Properties

### inspector

```swift title="Declaration"
@objc public var inspector: AnyObject?
```

### nonce

```swift title="Declaration"
@objc public var nonce: String?
```

### activeTabId

```swift title="Declaration"
@objc public var activeTabId: String?
```

### isResizing

```swift title="Declaration"
@objc public var isResizing: Bool
```

### lastHeightBottom

```swift title="Declaration"
@objc public var lastHeightBottom: Double
```

### lastWidthRight

```swift title="Declaration"
@objc public var lastWidthRight: Double
```

### position

```swift title="Declaration"
@objc public var position: String
```

### maxZIndex

```swift title="Declaration"
@objc public var maxZIndex: Int
```

### nextTabOriginalIndex

```swift title="Declaration"
@objc public var nextTabOriginalIndex: Int
```

### horizontalAlign

```swift title="Declaration"
@objc public var horizontalAlign: String
```

### verticalAlign

```swift title="Declaration"
@objc public var verticalAlign: String
```

### viewportWidth

```swift title="Declaration"
@objc public var viewportWidth: Double
```

### viewportHeight

```swift title="Declaration"
@objc public var viewportHeight: Double
```

### panelWidth

```swift title="Declaration"
@objc public var panelWidth: Double
```

### panelHeight

```swift title="Declaration"
@objc public var panelHeight: Double
```

### pendingDetachedTabs

```swift title="Declaration"
@objc public var pendingDetachedTabs: [TSWDetachedTabLayout]?
```

### isLoadingLayout

```swift title="Declaration"
@objc public var isLoadingLayout: Bool
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### toggleButton

```swift title="Declaration"
@objc public var toggleButton: TSWInspectorElement
```

### miniPanel

```swift title="Declaration"
@objc public var miniPanel: TSWInspectorElement
```

### panel

```swift title="Declaration"
@objc public var panel: TSWInspectorElement
```

### header

```swift title="Declaration"
@objc public var header: TSWInspectorElement
```

### tabsContainer

```swift title="Declaration"
@objc public var tabsContainer: TSWInspectorElement
```

### controls

```swift title="Declaration"
@objc public var controls: TSWInspectorElement
```

### floatingBtn

```swift title="Declaration"
@objc public var floatingBtn: TSWInspectorElement
```

### maximizeBtn

```swift title="Declaration"
@objc public var maximizeBtn: TSWInspectorElement
```

### hideBtn

```swift title="Declaration"
@objc public var hideBtn: TSWInspectorElement
```

### contentWrapper

```swift title="Declaration"
@objc public var contentWrapper: TSWInspectorElement
```

### builtinTabsContainer

```swift title="Declaration"
@objc public var builtinTabsContainer: TSWInspectorElement
```

### toggleGraph

```swift title="Declaration"
@objc public var toggleGraph: TSWGraph
```

### isMaximized

```swift title="Declaration"
@objc public var isMaximized: Bool
```

### isMobile

```swift title="Declaration"
@objc public var isMobile: Bool
```

### isSmallScreen

```swift title="Declaration"
@objc public var isSmallScreen: Bool
```

## Methods

### getSize

```swift title="Declaration"
@objc(getSize) public func getSize() -> CGSize
```

### detectMobile

```swift title="Declaration"
@objc(detectMobile) public func detectMobile() -> Bool
```

### updateViewport

```swift title="Declaration"
@objc(updateViewportWidth:height:) public func updateViewport(width: Double, height: Double)
```

### handleOrientationChange

```swift title="Declaration"
@objc(handleOrientationChange) public func handleOrientationChange()
```

### setupOrientationListener

```swift title="Declaration"
@objc(setupOrientationListener) public func setupOrientationListener()
```

### setupWindowResizeListener

```swift title="Declaration"
@objc(setupWindowResizeListener) public func setupWindowResizeListener()
```

### constrainWindowToBounds

```swift title="Declaration"
@objc(constrainWindowToBounds:) public func constrainWindowToBounds(_ windowPanel: TSWInspectorElement)
```

### setupShell

```swift title="Declaration"
@objc(setupShell) public func setupShell()
```

### setupResizing

```swift title="Declaration"
@objc(setupResizing) public func setupResizing()
```

### toggleMaximize

```swift title="Declaration"
@objc(toggleMaximize) public func toggleMaximize()
```

### hide

```swift title="Declaration"
@objc(hide) public func hide()
```

### show

```swift title="Declaration"
@objc(show:) public func show(_ tab: TSWTab)
```

### addTab

```swift title="Declaration"
@objc(addTab:) public func addTab(_ tab: TSWTab)
```

### addBuiltinTab

```swift title="Declaration"
@objc(addBuiltinTab:) public func addBuiltinTab(_ tab: TSWTab)
```

### removeTab

```swift title="Declaration"
@objc(removeTab:) public func removeTab(_ tab: TSWTab?)
```

### updatePanelSize

```swift title="Declaration"
@objc(updatePanelSize) public func updatePanelSize()
```

### checkHeaderScroll

```swift title="Declaration"
@objc(checkHeaderScroll) public func checkHeaderScroll()
```

### setupTabDragAndDrop

```swift title="Declaration"
@objc(setupTabDragAndDrop:) public func setupTabDragAndDrop(_ tab: TSWTab)
```

### createPreviewWindow

```swift title="Declaration"
@objc(createPreviewWindowTab:x:y:) public func createPreviewWindow(
    tab: TSWTab,
    x: Double,
    y: Double,
) -> TSWInspectorElement
```

### detachTab

```swift title="Declaration"
@objc(detachTab:x:y:) public func detachTab(_ tab: TSWTab, x: Double, y: Double)
```

### bringWindowToFront

```swift title="Declaration"
@objc(bringWindowToFront:) public func bringWindowToFront(_ windowPanel: TSWInspectorElement)
```

### setupDetachedWindowDrag

```swift title="Declaration"
@objc(setupDetachedWindowDragWindowPanel:header:tab:) public func setupDetachedWindowDrag(
    windowPanel: TSWInspectorElement,
    header: TSWInspectorElement,
    tab: TSWTab,
)
```

### setupDetachedWindowResize

```swift title="Declaration"
public func setupDetachedWindowResize(
    windowPanel: TSWInspectorElement,
    resizerTop: TSWInspectorElement,
    resizerRight: TSWInspectorElement,
    resizerBottom: TSWInspectorElement,
    resizerLeft: TSWInspectorElement,
    resizerCorner: TSWInspectorElement,
)
```

### reattachTab

```swift title="Declaration"
@objc(reattachTab:) public func reattachTab(_ tab: TSWTab)
```

### setActiveTab

```swift title="Declaration"
@objc(setActiveTab:) public func setActiveTab(_ id: String)
```

### togglePanel

```swift title="Declaration"
@objc(togglePanel) public func togglePanel()
```

### togglePosition

```swift title="Declaration"
@objc(togglePosition) public func togglePosition()
```

### setPosition

```swift title="Declaration"
@objc(setPosition2:) public func setPosition(_ targetPosition: String)
```

### saveLayout

```swift title="Declaration"
@objc(saveLayout) public func saveLayout()
```

### loadLayout

```swift title="Declaration"
@objc(loadLayout) public func loadLayout()
```

### restoreDetachedTabs

```swift title="Declaration"
@objc(restoreDetachedTabs) public func restoreDetachedTabs()
```

### setHorizontalAlign

```swift title="Declaration"
@objc(setHorizontalAlign2:) @discardableResult public func setHorizontalAlign(_ value: String) -> TSWProfiler
```

### setVerticalAlign

```swift title="Declaration"
@objc(setVerticalAlign2:) @discardableResult public func setVerticalAlign(_ value: String) -> TSWProfiler
```

### updateWidgetPosition

```swift title="Declaration"
@objc(updateWidgetPosition) public func updateWidgetPosition()
```

### isVertical

```swift title="Declaration"
@objc(isVertical) public func isVertical() -> Bool
```

### notifyLayoutChange

```swift title="Declaration"
@objc(notifyLayoutChange) public func notifyLayoutChange()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

