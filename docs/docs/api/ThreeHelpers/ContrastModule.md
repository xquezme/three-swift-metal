---
title: "ContrastModule"
sidebar_label: "ContrastModule"
description: "A contrast and pivot module."
---

```swift title="Declaration"
public final class ContrastModule: Module
```

A contrast and pivot module.

```js
const module = new ContrastModule( { contrast: 1, contrastPivot: 0.5 }, onChange );
```

```swift
let module = ContrastModule(params: ContrastParams(contrast: 1, contrastPivot: 0.5))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: ContrastParams = ContrastParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "contrast",
)
```

Creates a contrast module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "contrast",
)
```

Creates a contrast module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: ContrastParams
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

