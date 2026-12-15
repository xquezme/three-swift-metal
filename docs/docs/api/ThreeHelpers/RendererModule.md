---
title: "RendererModule"
sidebar_label: "RendererModule"
description: "A renderer tone mapping module."
---

```swift title="Declaration"
public final class RendererModule: Module
```

A renderer tone mapping module.

```js
const module = new RendererModule( { toneMapping: NoToneMapping, exposure: 1 }, onChange );
```

```swift
let module = RendererModule(params: RendererParams(toneMapping: NoToneMapping, exposure: 1))
```

## Initializers

### init

```swift title="Declaration"
public init(
    params: RendererParams = RendererParams(),
    onChange: ((Module) -> Void)? = nil,
    onRendererChange: ((RendererModule) -> Void)? = nil,
)
```

Creates a renderer module.

## Properties

### params

```swift title="Declaration"
public var params: RendererParams
```

The module parameters.

### defaultToneMapping

```swift title="Declaration"
public var defaultToneMapping: ToneMapping
```

The default tone mapping restored by `reset()`.

### defaultExposure

```swift title="Declaration"
public var defaultExposure: Double
```

The default exposure restored by `reset()`.

### onRendererChange

```swift title="Declaration"
public var onRendererChange: ((RendererModule) -> Void)?
```

The renderer change callback.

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

