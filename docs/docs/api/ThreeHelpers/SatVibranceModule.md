---
title: "SatVibranceModule"
sidebar_label: "SatVibranceModule"
description: "A combined saturation and vibrance module."
---

```swift title="Declaration"
public final class SatVibranceModule: Module
```

A combined saturation and vibrance module.

```js
const module = new SatVibranceModule( { saturation: 1, vibrance: 0 }, onChange );
```

```swift
let module = SatVibranceModule(params: SatVibranceParams())
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: SatVibranceParams = SatVibranceParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "satVibrance",
)
```

Creates a saturation and vibrance module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "satVibrance",
)
```

Creates a saturation and vibrance module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: SatVibranceParams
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

