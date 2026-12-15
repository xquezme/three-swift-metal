---
title: "Module"
sidebar_label: "Module"
description: "The base class for color grading card modules."
---

```swift title="Declaration"
open class Module
```

The base class for color grading card modules.

```js
const module = new Module( 'id', 'Name', {} );
```

```swift
let module = Module(id: "id", name: "Name")
```

## Initializers

### init

```swift title="Declaration"
public init(id: String, name: String, params: [String: Any] = [:])
```

Creates a module.

## Properties

### id

```swift title="Declaration"
public let id: String
```

The module identifier.

### name

```swift title="Declaration"
public let name: String
```

The display name.

### enabled

```swift title="Declaration"
public var enabled: Bool
```

Whether the module is applied.

### onChange

```swift title="Declaration"
public var onChange: ((Module) -> Void)?
```

The change callback.

### onRemove

```swift title="Declaration"
public var onRemove: ((String) -> Void)?
```

The remove callback.

### dragAndDrop

```swift title="Declaration"
public var dragAndDrop: Bool
```

Whether the card can be reordered.

### rawParams

```swift title="Declaration"
public var rawParams: [String: Any]
```

Raw base parameters for a direct base instance.

## Methods

### apply

```swift title="Declaration"
open func apply(_ buffer: [CGFloat]) -> [CGFloat]
```

Applies this module to every RGBA pixel in a Float32 LUT buffer and returns a new buffer.

### apply (2)

```swift title="Declaration"
open func apply(_ buffer: inout [CGFloat]) -> [CGFloat]
```

Applies this module to every RGBA pixel in a Float32 LUT buffer in place.

### applyPixel

```swift title="Declaration"
open func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> RGBColor
```

Transforms one RGB color. Subclasses override this method.

### applyPixel (2)

```swift title="Declaration"
open func applyPixel(_ r: Double, _ g: Double, _ b: Double, target: inout RGBColor)
```

Transforms one RGB color into a target value.

### onParamChange

```swift title="Declaration"
open func onParamChange()
```

Calls the change callback.

### reset

```swift title="Declaration"
open func reset()
```

Resets module parameters. Subclasses override this method.

### updateUI

```swift title="Declaration"
open func updateUI()
```

Updates the model state after a parameter change.

### toJSON

```swift title="Declaration"
open func toJSON() -> [String: Any]
```

Returns the serialized module identifier and parameters.

### fromJSON

```swift title="Declaration"
open func fromJSON(_ json: [String: Any])
```

Loads serialized module parameters.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

