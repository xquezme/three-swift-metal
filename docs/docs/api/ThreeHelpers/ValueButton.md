---
title: "ValueButton"
sidebar_label: "ValueButton"
description: "A button control."
---

```swift title="Declaration"
public final class ValueButton: Value
```

A button control.

```js
const button = new ValueButton( { text: 'Reset', value: () => reset() } );
```

```swift
let button = ValueButton(options: ValueButtonOptions(text: "Reset") { reset() })
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueButtonOptions = ValueButtonOptions())
```

Creates a button control.

### init (2)

```swift title="Declaration"
public convenience init(text: String = "Button", value: @escaping () -> Void =
```

Creates a button control with text and an action.

## Properties

### button

```swift title="Declaration"
public let button: InspectorElement
```

The button element.

### action

```swift title="Declaration"
public var action: () -> Void
```

The button action.

### text

```swift title="Declaration"
public var text: String
```

The button text.

## Methods

### click

```swift title="Declaration"
public func click()
```

Runs the button action.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

