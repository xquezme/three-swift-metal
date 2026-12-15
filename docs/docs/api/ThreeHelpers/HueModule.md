---
title: "HueModule"
sidebar_label: "HueModule"
description: "A hue shift module."
---

```swift title="Declaration"
public final class HueModule: Module
```

A hue shift module.

```js
const module = new HueModule( { hueShift: 0 }, onChange );
```

```swift
let module = HueModule(params: HueParams(hueShift: 0))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: HueParams = HueParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "hue",
)
```

Creates a hue shift module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "hue",
)
```

Creates a hue shift module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: HueParams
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

