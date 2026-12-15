---
title: "ExposureHueModule"
sidebar_label: "ExposureHueModule"
description: "An exposure, brightness, and hue module."
---

```swift title="Declaration"
public final class ExposureHueModule: Module
```

An exposure, brightness, and hue module.

```js
const module = new ExposureHueModule( { exposure: 0, brightness: 0, hueShift: 0 }, onChange );
```

```swift
let module = ExposureHueModule(params: ExposureHueParams())
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: ExposureHueParams = ExposureHueParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "exposureHue",
)
```

Creates an exposure and hue module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "exposureHue",
)
```

Creates an exposure and hue module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: ExposureHueParams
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

