---
title: "BrightnessModule"
sidebar_label: "BrightnessModule"
description: "A brightness module."
---

```swift title="Declaration"
public final class BrightnessModule: Module
```

A brightness module.

```js
const module = new BrightnessModule( { brightness: 0 }, onChange );
```

```swift
let module = BrightnessModule(params: BrightnessParams(brightness: 0))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: BrightnessParams = BrightnessParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "brightness",
)
```

Creates a brightness module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "brightness",
)
```

Creates a brightness module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: BrightnessParams
```

The module parameters.

## Methods

### applyPixel

```swift title="Declaration"
public override func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor
```

### reset

```swift title="Declaration"
public override func reset()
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

