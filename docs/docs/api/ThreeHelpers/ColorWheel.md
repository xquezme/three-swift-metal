---
title: "ColorWheel"
sidebar_label: "ColorWheel"
description: "A native model for the color balance wheel control."
---

```swift title="Declaration"
public final class ColorWheel
```

A native model for the color balance wheel control.

```js
const wheel = new ColorWheel( 'Shadows', { r: 0, g: 0, b: 0 }, onChange );
```

```swift
let wheel = ColorWheel(title: "Shadows", onChange: { values in print(values) })
```

## Initializers

### init

```swift title="Declaration"
public init(
    title: String,
    initialValues: ColorWheelValues = ColorWheelValues(),
    onChange: ((ColorWheelValues) -> Void)? = nil,
    onRemove: (() -> Void)? = nil,
)
```

Creates a color wheel model.

## Properties

### title

```swift title="Declaration"
public let title: String
```

The wheel title.

### values

```swift title="Declaration"
public var values: ColorWheelValues
```

The current wheel values.

### onChange

```swift title="Declaration"
public var onChange: ((ColorWheelValues) -> Void)?
```

The change callback.

### onRemove

```swift title="Declaration"
public var onRemove: (() -> Void)?
```

The remove callback.

## Methods

### setValues

```swift title="Declaration"
public func setValues(_ r: Double, _ g: Double, _ b: Double, _ y: Double? = nil)
```

Sets wheel values and updates the optional luminance value.

### handlePosition

```swift title="Declaration"
public func handlePosition(width: Double, height: Double? = nil) -> CGPoint
```

Computes the wheel handle position from the current values.

### setValuesFromPointer

```swift title="Declaration"
public func setValuesFromPointer(dx: Double, dy: Double, innerRadius: Double) -> ColorWheelValues
```

Sets values from a pointer offset relative to the wheel center.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

