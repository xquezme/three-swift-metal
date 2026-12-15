---
title: "SaturationModule"
sidebar_label: "SaturationModule"
description: "A saturation module."
---

```swift title="Declaration"
public final class SaturationModule: Module
```

A saturation module.

```js
const module = new SaturationModule( { saturation: 1 }, onChange );
```

```swift
let module = SaturationModule(params: SaturationParams(saturation: 1))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: SaturationParams = SaturationParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "saturation",
)
```

Creates a saturation module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "saturation",
)
```

Creates a saturation module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: SaturationParams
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

