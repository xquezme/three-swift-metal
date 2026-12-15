---
title: "ColorWheelModule"
sidebar_label: "ColorWheelModule"
description: "A color wheel module for lift, gamma balance, gain, and offset."
---

```swift title="Declaration"
public final class ColorWheelModule: Module
```

A color wheel module for lift, gamma balance, gain, and offset.

```js
const module = new ColorWheelModule( 'lift', 'Shadows', { r: 0, g: 0, b: 0, y: 0 }, onChange );
```

```swift
let module = ColorWheelModule(mode: "lift", title: "Shadows")
```

## Initializers

### init

```swift title="Declaration"
public init(
    mode: String,
    title: String,
    initialParams: ColorWheelValues = ColorWheelValues(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String? = nil,
)
```

Creates a color wheel module.

### init (2)

```swift title="Declaration"
public convenience init(
    mode: String,
    title: String,
    initialParams: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String? = nil,
)
```

Creates a color wheel module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: ColorWheelValues
```

The module parameters.

### mode

```swift title="Declaration"
public let mode: String
```

The grading mode: `lift`, `gammaBal`, `gain`, or `offset`.

### wheel

```swift title="Declaration"
public var wheel: ColorWheel!
```

The wheel model.

## Methods

### applyPixel

```swift title="Declaration"
public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor
```

### reset

```swift title="Declaration"
public override func reset()
```

### updateUI

```swift title="Declaration"
public override func updateUI()
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

### fromJSON

```swift title="Declaration"
public override func fromJSON(_ json: [String: Any])
```

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

