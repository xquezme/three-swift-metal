---
title: "Item"
sidebar_label: "Item"
description: "A hierarchical inspector list item."
---

```swift title="Declaration"
public final class Item
```

A hierarchical inspector list item.

```js
const item = new Item( 'Geometry', 'Mesh' );
item.add( new Item( 'Triangles', '12' ) );
```

```swift
let item = Item("Geometry", "Mesh")
item.add(Item("Triangles", "12"))
```

## Initializers

### init

```swift title="Declaration"
public init(_ data: Any?...)
```

Creates an item with cell values.

## Properties

### children

```swift title="Declaration"
public var children: [Item] = []
```

The child items.

### isOpen

```swift title="Declaration"
public var isOpen: Bool = true
```

Whether child items are shown.

### isCollapsible

```swift title="Declaration"
public var isCollapsible: Bool = false
```

Whether the item shows a toggler without children.

### childrenContainer

```swift title="Declaration"
public private(set) var childrenContainer: InspectorElement?
```

The child container element.

### parent

```swift title="Declaration"
public weak var parent: AnyObject?
```

The parent item or list.

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The item wrapper element.

### itemRow

```swift title="Declaration"
public let itemRow: InspectorElement
```

The item row element.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Arbitrary user data.

### data

```swift title="Declaration"
public var data: [Any?] = []
```

The cell values.

### isHidden

```swift title="Declaration"
public var isHidden: Bool
```

Whether the item row is hidden.

## Methods

### onItemClick

```swift title="Declaration"
public func onItemClick(_ event: InspectorEvent? = nil)
```

Handles a click on the item row.

### add

```swift title="Declaration"
public func add(_ item: Item, at index: Int? = nil) -> Self
```

Adds a child item at an index.

### remove

```swift title="Declaration"
public func remove(_ item: Item) -> Self
```

Removes a child item.

### updateToggler

```swift title="Declaration"
public func updateToggler()
```

Updates the toggler and open state.

### setCollapsible

```swift title="Declaration"
public func setCollapsible(_ collapsible: Bool) -> Self
```

Sets whether the item is collapsible.

### toggle

```swift title="Declaration"
public func toggle() -> Self
```

Toggles the open state.

### close

```swift title="Declaration"
public func close() -> Self
```

Closes the item.

### show

```swift title="Declaration"
public func show() -> Self
```

Shows the item.

### hide

```swift title="Declaration"
public func hide() -> Self
```

Hides the item.

### setValue

```swift title="Declaration"
public func setValue(_ index: Int, _ value: Any?) -> Self
```

Sets a cell value.

### getValue

```swift title="Declaration"
public func getValue(_ index: Int) -> Any?
```

Returns a cell value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

