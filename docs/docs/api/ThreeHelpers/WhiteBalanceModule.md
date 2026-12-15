---
title: "WhiteBalanceModule"
sidebar_label: "WhiteBalanceModule"
description: "A white balance module."
---

```swift title="Declaration"
public final class WhiteBalanceModule: Module
```

A white balance module.

```js
const module = new WhiteBalanceModule( { temperature: 0, tint: 0 }, onChange );
```

```swift
let module = WhiteBalanceModule(params: WhiteBalanceParams(temperature: 0, tint: 0))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: WhiteBalanceParams = WhiteBalanceParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "whiteBalance",
)
```

Creates a white balance module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "whiteBalance",
)
```

Creates a white balance module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: WhiteBalanceParams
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

