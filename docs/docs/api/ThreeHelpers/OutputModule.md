---
title: "OutputModule"
sidebar_label: "OutputModule"
description: "An output file name module."
---

```swift title="Declaration"
public final class OutputModule: Module
```

An output file name module.

```js
const module = new OutputModule( { fileName: 'My Color Grading' }, onChange );
```

```swift
let module = OutputModule(params: OutputParams(fileName: "My Color Grading"))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: OutputParams = OutputParams(),
    onChange: ((Module) -> Void)? = nil,
)
```

Creates an output module.

## Properties

### params

```swift title="Declaration"
public var params: OutputParams
```

The module parameters.

## Methods

### setFileName

```swift title="Declaration"
public func setFileName(_ fileName: String)
```

Updates the file name and notifies the change callback.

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

