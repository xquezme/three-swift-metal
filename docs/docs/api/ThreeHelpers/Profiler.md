---
title: "Profiler"
sidebar_label: "Profiler"
description: "The profiler panel with tabs, resizing, detachment, and layout storage."
---

```swift title="Declaration"
public final class Profiler
```

The profiler panel with tabs, resizing, detachment, and layout storage.

```js
const profiler = new Profiler( inspector, { nonce } );
profiler.addTab( new Tab( 'Parameters' ) );
```

```swift
let profiler = Profiler(inspector: inspector, options: ProfilerOptions(nonce: nonce))
profiler.addTab(Tab("Parameters"))
```

## Nested Types

### DetachedWindow

```swift title="Declaration"
public final class DetachedWindow
```

A detached tab window.

#### Initializers

##### init

```swift title="Declaration"
public init(panel: InspectorElement, tab: Tab?)
```

Creates a detached window.

#### Properties

##### panel

```swift title="Declaration"
public let panel: InspectorElement
```

The detached panel element.

##### tab

```swift title="Declaration"
public weak var tab: Tab?
```

The detached tab.

## Initializers

### init

```swift title="Declaration"
public init(inspector: AnyObject? = nil, options: ProfilerOptions = ProfilerOptions())
```

Creates a profiler.

## Properties

### inspector

```swift title="Declaration"
public weak var inspector: AnyObject?
```

The owner of the profiler.

### nonce

```swift title="Declaration"
public let nonce: String?
```

The content security policy nonce.

### tabs

```swift title="Declaration"
public var tabs: [String: Tab] = [:]
```

The registered tabs keyed by identifier.

### activeTabId

```swift title="Declaration"
public var activeTabId: String?
```

The active tab identifier.

### isResizing

```swift title="Declaration"
public var isResizing: Bool = false
```

Whether the panel is resizing.

### lastHeightBottom

```swift title="Declaration"
public var lastHeightBottom: Double = 350
```

The saved height for the bottom position.

### lastWidthRight

```swift title="Declaration"
public var lastWidthRight: Double = 450
```

The saved width for the right position.

### position

```swift title="Declaration"
public var position: String = "bottom"
/// The detached windows.
```

The panel position: `bottom` or `right`.

### detachedWindows

```swift title="Declaration"
public var detachedWindows: [DetachedWindow] = []
```

### maxZIndex

```swift title="Declaration"
public var maxZIndex: Int = 1002
```

The highest detached window z-index.

### nextTabOriginalIndex

```swift title="Declaration"
public var nextTabOriginalIndex: Int = 0
```

The next permanent tab order index.

### horizontalAlign

```swift title="Declaration"
public var horizontalAlign: String = "right"
/// The vertical alignment of the toggle widget.
```

The horizontal alignment of the toggle widget.

### verticalAlign

```swift title="Declaration"
public var verticalAlign: String = "top"
/// The current viewport width.
```

### viewportWidth

```swift title="Declaration"
public var viewportWidth: Double = 1280
```

### viewportHeight

```swift title="Declaration"
public var viewportHeight: Double = 720
```

The current viewport height.

### panelWidth

```swift title="Declaration"
public private(set) var panelWidth: Double = 0
```

The current panel width.

### panelHeight

```swift title="Declaration"
public private(set) var panelHeight: Double = 350
```

The current panel height.

### pendingDetachedTabs

```swift title="Declaration"
public var pendingDetachedTabs: [DetachedTabLayout]?
```

The pending detached tabs restored from storage.

### isLoadingLayout

```swift title="Declaration"
public private(set) var isLoadingLayout: Bool = false
```

Whether a saved layout is loading.

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The root element.

### toggleButton

```swift title="Declaration"
public let toggleButton: InspectorElement
```

The profiler toggle button.

### miniPanel

```swift title="Declaration"
public let miniPanel: InspectorElement
```

The mini panel element.

### panel

```swift title="Declaration"
public let panel: InspectorElement
```

The profiler panel element.

### header

```swift title="Declaration"
public let header: InspectorElement
```

The profiler header element.

### tabsContainer

```swift title="Declaration"
public let tabsContainer: InspectorElement
```

The tab container element.

### controls

```swift title="Declaration"
public let controls: InspectorElement
```

The header controls container.

### floatingBtn

```swift title="Declaration"
public let floatingBtn: InspectorElement
```

The floating position button.

### maximizeBtn

```swift title="Declaration"
public let maximizeBtn: InspectorElement
```

The maximize button.

### hideBtn

```swift title="Declaration"
public let hideBtn: InspectorElement
```

The hide button.

### contentWrapper

```swift title="Declaration"
public let contentWrapper: InspectorElement
```

The content wrapper element.

### builtinTabsContainer

```swift title="Declaration"
public let builtinTabsContainer: InspectorElement
```

The builtin tab buttons container.

### toggleGraph

```swift title="Declaration"
public let toggleGraph: Graph
```

The toggle button performance graph.

### isMaximized

```swift title="Declaration"
public var isMaximized: Bool
```

The panel width and height for the current state.

### isMobile

```swift title="Declaration"
public var isMobile: Bool
```

Whether the device is a mobile device.

### isSmallScreen

```swift title="Declaration"
public var isSmallScreen: Bool
```

Whether the viewport is small.

## Methods

### addEventListener

```swift title="Declaration"
public func addEventListener(_ type: String, _ handler: @escaping (ProfilerEvent) -> Void) -> UUID
```

Adds a profiler event listener and returns its token.

### removeEventListener

```swift title="Declaration"
public func removeEventListener(_ type: String, _ token: UUID)
```

Removes a profiler event listener by token.

### getSize

```swift title="Declaration"
public func getSize() -> CGSize
```

Returns the visible panel size. The size is zero when the panel is hidden or has no tabs.

### detectMobile

```swift title="Declaration"
public func detectMobile() -> Bool
```

Detects a mobile device.

### updateViewport

```swift title="Declaration"
public func updateViewport(width: Double, height: Double)
```

Applies the current viewport constraints.

### handleOrientationChange

```swift title="Declaration"
public func handleOrientationChange()
```

Handles an orientation change on mobile devices.

### setupOrientationListener

```swift title="Declaration"
public func setupOrientationListener()
```

Registers the initial orientation state.

### setupWindowResizeListener

```swift title="Declaration"
public func setupWindowResizeListener()
```

Applies small-screen and mobile state after a viewport change.

### constrainWindowToBounds

```swift title="Declaration"
public func constrainWindowToBounds(_ windowPanel: InspectorElement)
```

Constrains a detached window panel to the viewport bounds.

### setupShell

```swift title="Declaration"
public func setupShell()
```

Creates the panel shell elements.

### setupResizing

```swift title="Declaration"
public func setupResizing()
```

Sets up the panel resize handle.

### toggleMaximize

```swift title="Declaration"
public func toggleMaximize()
```

Toggles the maximized panel state.

### hide

```swift title="Declaration"
public func hide()
```

Hides the mini panel.

### show

```swift title="Declaration"
public func show(_ tab: Tab)
```

Shows a builtin tab in the mini panel.

### addTab

```swift title="Declaration"
public func addTab(_ tab: Tab)
```

Adds a tab to the profiler.

### addBuiltinTab

```swift title="Declaration"
public func addBuiltinTab(_ tab: Tab)
```

Adds the builtin button and mini content for a builtin tab.

### removeTab

```swift title="Declaration"
public func removeTab(_ tab: Tab?)
```

Removes a tab from the profiler.

### updatePanelSize

```swift title="Declaration"
public func updatePanelSize()
```

Updates the panel size for the visible tab state.

### checkHeaderScroll

```swift title="Declaration"
public func checkHeaderScroll()
```

Updates the horizontal header scroll state.

### setupTabDragAndDrop

```swift title="Declaration"
public func setupTabDragAndDrop(_ tab: Tab)
```

Sets up tab click and drag behavior.

### createPreviewWindow

```swift title="Declaration"
public func createPreviewWindow(tab: Tab, x: Double, y: Double) -> InspectorElement
```

Creates a preview window during tab dragging.

### detachTab

```swift title="Declaration"
public func detachTab(_ tab: Tab, x: Double, y: Double)
```

Detaches a tab into a floating window.

### createDetachedWindow

```swift title="Declaration"
public func createDetachedWindow(tab: Tab, x: Double, y: Double) -> DetachedWindow
```

Creates a detached window for a tab.

### bringWindowToFront

```swift title="Declaration"
public func bringWindowToFront(_ windowPanel: InspectorElement)
```

Brings a detached window to the front.

### setupDetachedWindowDrag

```swift title="Declaration"
public func setupDetachedWindowDrag(windowPanel: InspectorElement, header: InspectorElement, tab: Tab)
```

Sets up detached window dragging.

### setupDetachedWindowResize

```swift title="Declaration"
public func setupDetachedWindowResize(
    windowPanel: InspectorElement,
    resizerTop: InspectorElement,
    resizerRight: InspectorElement,
    resizerBottom: InspectorElement,
    resizerLeft: InspectorElement,
    resizerCorner: InspectorElement,
)
```

Sets up detached window resizing.

### reattachTab

```swift title="Declaration"
public func reattachTab(_ tab: Tab)
```

Reattaches a detached tab to the panel.

### setActiveTab

```swift title="Declaration"
public func setActiveTab(_ id: String)
```

Activates a tab by identifier.

### togglePanel

```swift title="Declaration"
public func togglePanel()
```

Toggles the panel open state.

### togglePosition

```swift title="Declaration"
public func togglePosition()
```

Toggles the panel position between bottom and right.

### setPosition

```swift title="Declaration"
public func setPosition(_ targetPosition: String)
```

Moves the panel to a position.

### saveLayout

```swift title="Declaration"
public func saveLayout()
```

Saves the panel layout to inspector storage.

### loadLayout

```swift title="Declaration"
public func loadLayout()
```

Loads the panel layout from inspector storage.

### restoreDetachedTabs

```swift title="Declaration"
public func restoreDetachedTabs()
```

Restores detached tabs from a saved layout.

### setHorizontalAlign

```swift title="Declaration"
public func setHorizontalAlign(_ value: String) -> Self
```

Sets the horizontal alignment of the toggle widget.

### setVerticalAlign

```swift title="Declaration"
public func setVerticalAlign(_ value: String) -> Self
```

Sets the vertical alignment of the toggle widget.

### updateWidgetPosition

```swift title="Declaration"
public func updateWidgetPosition()
```

Updates the toggle and mini panel alignment.

### isVertical

```swift title="Declaration"
public func isVertical() -> Bool
```

Returns true when the panel is vertical.

### notifyLayoutChange

```swift title="Declaration"
public func notifyLayoutChange()
```

Dispatches layout change events.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases profiler resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

