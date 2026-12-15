---
title: "VibranceModule"
sidebar_label: "VibranceModule"
description: "A vibrance module."
---

```swift title="Declaration"
public final class VibranceModule: Module
```

A vibrance module.

```js
const module = new VibranceModule( { vibrance: 0 }, onChange );
```

```swift
let module = VibranceModule(params: VibranceParams(vibrance: 0))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: VibranceParams = VibranceParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "vibrance",
)
```

Creates a vibrance module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "vibrance",
)
```

Creates a vibrance module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: VibranceParams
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

