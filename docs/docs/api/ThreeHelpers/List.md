---
title: "List"
sidebar_label: "List"
description: "A table-like inspector list."
---

```swift title="Declaration"
public final class List
```

A table-like inspector list.

```js
const list = new List( 'Name', 'Count', 'Size' );
list.add( new Item( 'Textures', '4', '2 MB' ) );
```

```swift
let list = List("Name", "Count", "Size")
list.add(Item("Textures", "4", "2 MB"))
```

## Initializers

### init

```swift title="Declaration"
public init(_ headers: String...)
```

Creates a list with headers.

## Properties

### headers

```swift title="Declaration"
public let headers: [String]
```

The column headers.

### children

```swift title="Declaration"
public var children: [Item] = []
```

The list items.

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The list container element.

### id

```swift title="Declaration"
public let id: String
```

The list identifier.

### headerRow

```swift title="Declaration"
public let headerRow: InspectorElement
```

The list header row element.

### gridTemplate

```swift title="Declaration"
public private(set) var gridTemplate: String?
```

The grid template string.

### viewMode

```swift title="Declaration"
public private(set) var viewMode: String = "list"
```

The current view mode.

## Methods

### setGridStyle

```swift title="Declaration"
public func setGridStyle(_ gridTemplate: String)
```

Sets the grid template for rows and headers.

### setViewMode

```swift title="Declaration"
public func setViewMode(_ mode: String)
```

Sets the view mode. The `grid` mode enables grid layout.

### add

```swift title="Declaration"
public func add(_ item: Item) -> Self
```

Adds an item.

### remove

```swift title="Declaration"
public func remove(_ item: Item) -> Self
```

Removes an item.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

