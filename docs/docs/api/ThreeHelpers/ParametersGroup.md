---
title: "ParametersGroup"
sidebar_label: "ParametersGroup"
description: "A collapsible group of parameters."
---

```swift title="Declaration"
public final class ParametersGroup
```

A collapsible group of parameters.

```js
const group = parameters.createGroup( 'Transform' );
group.add( object, 'visible' ).name( 'Visible' );
```

```swift
let group = parameters.createGroup("Transform")
group.addBoolean(object, \.visible).name("Visible")
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Parameters?, name: String)
```

Creates a parameters group.

## Properties

### parameters

```swift title="Declaration"
public weak var parameters: Parameters?
```

The owning parameters tab.

### paramList

```swift title="Declaration"
public let paramList: Item
```

The group item.

### objects

```swift title="Declaration"
public var objects: [ParameterRecord] = []
```

The registered parameter records.

## Methods

### close

```swift title="Declaration"
public func close() -> Self
```

Closes the group.

### name

```swift title="Declaration"
public func name(_ name: String) -> Self
```

Renames the group.

### show

```swift title="Declaration"
public func show() -> Self
```

Shows the group.

### hide

```swift title="Declaration"
public func hide() -> Self
```

Hides the group.

### addFolder

```swift title="Declaration"
public func addFolder(_ name: String) -> ParametersGroup
```

Adds a nested folder.

### addString

```swift title="Declaration"
public func addString(
    name: String? = nil,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
) -> ParameterEditor
```

Adds a string parameter.

### addBoolean

```swift title="Declaration"
public func addBoolean(
    name: String? = nil,
    get: @escaping () -> Bool,
    set: @escaping (Bool) -> Void,
) -> ParameterEditor
```

Adds a boolean parameter.

### addNumber

```swift title="Declaration"
public func addNumber(
    name: String? = nil,
    get: @escaping () -> Double,
    set: @escaping (Double) -> Void,
    min: Double = -.infinity,
    max: Double = .infinity,
    step: Double = 0.1,
) -> ParameterEditor
```

Adds a numeric input parameter.

### addSlider

```swift title="Declaration"
public func addSlider(
    name: String? = nil,
    get: @escaping () -> Double,
    set: @escaping (Double) -> Void,
    min: Double = 0,
    max: Double = 1,
    step: Double = 0.01,
) -> ParameterEditor
```

Adds a slider parameter.

### addSelect

```swift title="Declaration"
public func addSelect(
    name: String? = nil,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
    options: ValueSelectOptions,
) -> ParameterEditor
```

Adds a select parameter.

### addColor

```swift title="Declaration"
public func addColor(
    name: String? = nil,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
) -> ParameterEditor
```

Adds a color parameter stored as a CSS hex string.

### addColorValue

```swift title="Declaration"
public func addColorValue(
    name: String? = nil,
    get: @escaping () -> Color,
    set: @escaping (Color) -> Void,
) -> ParameterEditor
```

Adds a color parameter stored as a `Color` value.

### addButton

```swift title="Declaration"
public func addButton(name: String, action: @escaping () -> Void) -> ParameterEditor
```

Adds a button.

### addString (2)

```swift title="Declaration"
public func addString<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor
```

Adds a string parameter bound to a writable key path.

### addBoolean (2)

```swift title="Declaration"
public func addBoolean<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Bool>) -> ParameterEditor
```

Adds a boolean parameter bound to a writable key path.

### addNumber (2)

```swift title="Declaration"
public func addNumber<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, Double>,
    min: Double = -.infinity,
    max: Double = .infinity,
    step: Double = 0.1,
) -> ParameterEditor
```

Adds a numeric parameter bound to a writable key path.

### addNumber (3)

```swift title="Declaration"
public func addNumber<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
    min: Double = -.infinity,
    max: Double = .infinity,
    step: Double = 0.1,
) -> ParameterEditor
```

Adds a numeric parameter bound to a writable `CGFloat` key path.

### addSlider (2)

```swift title="Declaration"
public func addSlider<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, Double>,
    min: Double = 0,
    max: Double = 1,
    step: Double = 0.01,
) -> ParameterEditor
```

Adds a slider parameter bound to a writable key path.

### addSlider (3)

```swift title="Declaration"
public func addSlider<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
    min: Double = 0,
    max: Double = 1,
    step: Double = 0.01,
) -> ParameterEditor
```

Adds a slider parameter bound to a writable `CGFloat` key path.

### addSelect (2)

```swift title="Declaration"
public func addSelect<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, String>,
    options: ValueSelectOptions,
) -> ParameterEditor
```

Adds a select parameter bound to a writable key path.

### addColor (2)

```swift title="Declaration"
public func addColor<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor
```

Adds a color parameter bound to a writable string key path.

### addColor (3)

```swift title="Declaration"
public func addColor<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Color>) -> ParameterEditor
```

Adds a color parameter bound to a writable `Color` key path.

### addButton (2)

```swift title="Declaration"
public func addButton<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, () -> Void>,
    title: String? = nil,
) -> ParameterEditor
```

Adds a button bound to a writable function key path.

### add

```swift title="Declaration"
public func add<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor
```

Adds a string parameter bound to a writable key path.

### add (2)

```swift title="Declaration"
public func add<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Bool>) -> ParameterEditor
```

Adds a boolean parameter bound to a writable key path.

### add (3)

```swift title="Declaration"
public func add<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, Double>,
    min: Double = -.infinity,
    max: Double = .infinity,
) -> ParameterEditor
```

Adds a numeric parameter bound to a writable key path.

### add (4)

```swift title="Declaration"
public func add<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
    min: Double = -.infinity,
    max: Double = .infinity,
) -> ParameterEditor
```

Adds a numeric parameter bound to a writable `CGFloat` key path.

### add (5)

```swift title="Declaration"
public func add<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, String>,
    options: ValueSelectOptions,
) -> ParameterEditor
```

Adds a select parameter bound to a writable key path.

### add (6)

```swift title="Declaration"
public func add<T: AnyObject>(
    _ object: T,
    _ keyPath: ReferenceWritableKeyPath<T, String>,
    isColor: Bool,
) -> ParameterEditor
```

Adds a color parameter bound to a writable string key path.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

