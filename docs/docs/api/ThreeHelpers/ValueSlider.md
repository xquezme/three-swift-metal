---
title: "ValueSlider"
sidebar_label: "ValueSlider"
description: "A slider control paired with a numeric input."
---

```swift title="Declaration"
public final class ValueSlider: Value
```

A slider control paired with a numeric input.

```js
const slider = new ValueSlider( { value: 0.5, min: 0, max: 1, step: 0.01 } );
```

```swift
let slider = ValueSlider(options: ValueSliderOptions(value: 0.5))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueSliderOptions = ValueSliderOptions())
```

Creates a slider control.

### init (2)

```swift title="Declaration"
public convenience init(value: Double = 0, min: Double = 0, max: Double = 1, step: Double = 0.01)
```

Creates a slider control with explicit values.

## Properties

### slider

```swift title="Declaration"
public let slider: InspectorElement
```

The range input element.

### numberInput

```swift title="Declaration"
public let numberInput: InspectorElement
```

The numeric input element.

## Methods

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: Double) -> Self
```

Sets the slider value.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> Double
```

Returns the parsed slider value.

### step

```swift title="Declaration"
public func step(_ value: Double) -> Self
```

Sets the slider and input step size.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

