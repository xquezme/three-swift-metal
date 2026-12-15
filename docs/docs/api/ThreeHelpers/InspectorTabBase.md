---
title: "InspectorTabBase"
sidebar_label: "InspectorTabBase"
description: "The shared base class for tabs that wrap an inspector tab model."
---

```swift title="Declaration"
open class InspectorTabBase: EventDispatcher, InspectorTabController
```

The shared base class for tabs that wrap an inspector tab model.

## Initializers

### init

```swift title="Declaration"
public init(_ title: String, options: TabOptions = TabOptions())
```

Creates a tab controller.

## Properties

### tab

```swift title="Declaration"
public let tab: Tab
```

The tab model.

### title

```swift title="Declaration"
public var title: String
```

The tab title.

### id

```swift title="Declaration"
public var id: String
```

The tab identifier.

### button

```swift title="Declaration"
public var button: InspectorElement
```

The tab button element.

### content

```swift title="Declaration"
public var content: InspectorElement
```

The tab content element.

### isVisible

```swift title="Declaration"
public var isVisible: Bool
```

Whether the tab is visible.

### allowDetach

```swift title="Declaration"
public var allowDetach: Bool
```

Whether the tab can detach into a separate window.

### builtin

```swift title="Declaration"
public var builtin: Bool
```

Whether the tab appears in the profiler toggle button.

### icon

```swift title="Declaration"
public var icon: String?
```

The builtin icon markup.

### isDetached

```swift title="Declaration"
public var isDetached: Bool
```

Whether the tab is detached.

### detachedWindow

```swift title="Declaration"
public var detachedWindow: Profiler.DetachedWindow?
```

The detached window when the tab is detached.

### builtinButton

```swift title="Declaration"
public var builtinButton: InspectorElement?
```

The builtin button element.

### miniContent

```swift title="Declaration"
public var miniContent: InspectorElement?
```

The mini panel content element.

### originalIndex

```swift title="Declaration"
public var originalIndex: Int?
```

The original tab order index.

### isActive

```swift title="Declaration"
open var isActive: Bool
```

Whether the tab is active.

### profiler

```swift title="Declaration"
public var profiler: Profiler?
```

The profiler that contains this tab.

### inspector

```swift title="Declaration"
public var inspector: AnyObject?
```

The inspector that owns this tab.

## Methods

### initialize

```swift title="Declaration"
open func initialize(inspector: Inspector)
```

Initializes the controller once for an inspector.

### update

```swift title="Declaration"
open func update(inspector: Inspector)
```

Updates the controller for the current frame.

### setActive

```swift title="Declaration"
open func setActive(_ isActive: Bool)
```

Sets the active state.

### show

```swift title="Declaration"
open func show()
```

Shows the tab.

### hide

```swift title="Declaration"
open func hide()
```

Hides the tab.

### showBuiltin

```swift title="Declaration"
open func showBuiltin()
```

Shows the builtin button and mini panel content.

### hideBuiltin

```swift title="Declaration"
open func hideBuiltin()
```

Hides the builtin button and mini panel content.

### dispose

```swift title="Declaration"
open func dispose()
```

Releases tab resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

