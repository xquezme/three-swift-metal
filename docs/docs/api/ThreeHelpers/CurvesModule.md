---
title: "CurvesModule"
sidebar_label: "CurvesModule"
description: "A tone curves module."
---

```swift title="Declaration"
public final class CurvesModule: Module
```

A tone curves module.

```js
const module = new CurvesModule( { curves: CurveDefaults }, onChange );
```

```swift
let module = CurvesModule(params: CurvesParams(curves: .identity))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: CurvesParams = CurvesParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "curves",
)
```

Creates a curves module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: CurveSet,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "curves",
)
```

Creates a curves module from a curve set.

### init (3)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "curves",
)
```

Creates a curves module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: CurvesParams
```

The module parameters.

### curveEditor

```swift title="Declaration"
public var curveEditor: CurveEditor!
```

The curve editor model.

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

