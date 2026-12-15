---
title: "ExposureModule"
sidebar_label: "ExposureModule"
description: "An exposure module."
---

```swift title="Declaration"
public final class ExposureModule: Module
```

An exposure module.

```js
const module = new ExposureModule( { exposure: 0 }, onChange );
```

```swift
let module = ExposureModule(params: ExposureParams(exposure: 0))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: ExposureParams = ExposureParams(),
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "exposure",
)
```

Creates an exposure module.

### init (2)

```swift title="Declaration"
public convenience init(
    params: ColorGradingParams,
    onChange: ((Module) -> Void)? = nil,
    onRemove: ((String) -> Void)? = nil,
    id: String = "exposure",
)
```

Creates an exposure module from full grading parameters.

## Properties

### params

```swift title="Declaration"
public var params: ExposureParams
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

