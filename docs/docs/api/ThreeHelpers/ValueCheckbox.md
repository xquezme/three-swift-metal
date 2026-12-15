---
title: "ValueCheckbox"
sidebar_label: "ValueCheckbox"
description: "A checkbox value control."
---

```swift title="Declaration"
public final class ValueCheckbox: Value
```

A checkbox value control.

```js
const checkbox = new ValueCheckbox( { value: true } );
```

```swift
let checkbox = ValueCheckbox(options: ValueCheckboxOptions(value: true))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueCheckboxOptions = ValueCheckboxOptions())
```

Creates a checkbox control.

### init (2)

```swift title="Declaration"
public convenience init(value: Bool)
```

Creates a checkbox control with an initial value.

## Properties

### checkbox

```swift title="Declaration"
public let checkbox: InspectorElement
```

The checkbox input element.

### label

```swift title="Declaration"
public let label: InspectorElement
```

The label element.

## Methods

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: Bool) -> Self
```

Sets the checked state.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> Bool
```

Returns the checked state.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

