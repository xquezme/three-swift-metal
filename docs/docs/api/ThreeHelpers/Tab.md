---
title: "Tab"
sidebar_label: "Tab"
description: "A tab in the profiler panel."
---

```swift title="Declaration"
public final class Tab
```

A tab in the profiler panel.

```js
const tab = new Tab( 'My Tab', { allowDetach: true } );
```

```swift
let tab = Tab("My Tab", options: TabOptions(allowDetach: true))
```

## Initializers

### init

```swift title="Declaration"
public init(_ title: String, options: TabOptions = TabOptions())
```

Creates a tab.

### init (2)

```swift title="Declaration"
public convenience init(_ title: String, allowDetach: Bool, builtin: Bool = false, icon: String? = nil)
```

Creates a tab with explicit option values.

## Properties

### title

```swift title="Declaration"
public let title: String
```

The tab title.

### id

```swift title="Declaration"
public let id: String
```

The tab identifier.

### button

```swift title="Declaration"
public let button: InspectorElement
```

The tab button element.

### content

```swift title="Declaration"
public let content: InspectorElement
```

The tab content element.

### isVisible

```swift title="Declaration"
public var isVisible: Bool = true
```

Whether the tab is visible.

### isDetached

```swift title="Declaration"
public var isDetached: Bool = false
```

Whether the tab is detached.

### detachedWindow

```swift title="Declaration"
public var detachedWindow: Profiler.DetachedWindow?
```

The detached window when the tab is detached.

### allowDetach

```swift title="Declaration"
public var allowDetach: Bool
```

Whether the tab can detach.

### builtin

```swift title="Declaration"
public var builtin: Bool
```

Whether the tab is a builtin tab.

### icon

```swift title="Declaration"
public var icon: String?
```

The builtin icon markup.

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

### profiler

```swift title="Declaration"
public weak var profiler: Profiler?
```

The owning profiler.

### onVisibilityChange

```swift title="Declaration"
public var onVisibilityChange: (() -> Void)?
```

The visibility change callback.

### originalIndex

```swift title="Declaration"
public var originalIndex: Int?
```

The original tab order index.

### inspector

```swift title="Declaration"
public var inspector: AnyObject?
```

The owner of the profiler.

### isActive

```swift title="Declaration"
public var isActive: Bool
```

Whether the tab is active.

## Methods

### initialize

```swift title="Declaration"
public func initialize()
```

Initializes the tab for an inspector.

### update

```swift title="Declaration"
public func update()
```

Syncs the tab elements with the tab state.

### setActive

```swift title="Declaration"
public func setActive(_ isActive: Bool)
```

Sets the active state.

### show

```swift title="Declaration"
public func show()
```

Shows the tab.

### hide

```swift title="Declaration"
public func hide()
```

Hides the tab.

### showBuiltin

```swift title="Declaration"
public func showBuiltin()
```

Shows the builtin button and mini panel content.

### hideBuiltin

```swift title="Declaration"
public func hideBuiltin()
```

Hides the builtin button and mini panel content.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases tab resources.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

