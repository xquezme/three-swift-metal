---
title: "InspectorClassList"
sidebar_label: "InspectorClassList"
description: "A list of CSS class names for an inspector element."
---

```swift title="Declaration"
public final class InspectorClassList
```

A list of CSS class names for an inspector element.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty class list.

### init (2)

```swift title="Declaration"
public init(_ className: String)
```

Creates a class list from a space-separated string.

## Properties

### value

```swift title="Declaration"
public var value: String
```

The class names joined by spaces.

## Methods

### set

```swift title="Declaration"
public func set(_ className: String)
```

Replaces all class names from a space-separated string.

### add

```swift title="Declaration"
public func add(_ classNames: String...)
```

Adds class names.

### remove

```swift title="Declaration"
public func remove(_ classNames: String...)
```

Removes class names.

### contains

```swift title="Declaration"
public func contains(_ name: String) -> Bool
```

Returns true when the class name is present.

### toggle

```swift title="Declaration"
public func toggle(_ name: String, _ force: Bool? = nil) -> Bool
```

Toggles a class name and returns its new state.

### all

```swift title="Declaration"
public func all() -> [String]
```

Returns all class names in order.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

