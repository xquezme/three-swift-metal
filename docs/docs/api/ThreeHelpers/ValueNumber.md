---
title: "ValueNumber"
sidebar_label: "ValueNumber"
description: "A numeric input with clamping and vertical drag support."
---

```swift title="Declaration"
public final class ValueNumber: Value
```

A numeric input with clamping and vertical drag support.

```js
const input = new ValueNumber( { value: 1, step: 0.1, min: 0, max: 10 } );
```

```swift
let input = ValueNumber(options: ValueNumberOptions(value: 1, step: 0.1, min: 0, max: 10))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueNumberOptions = ValueNumberOptions())
```

Creates a number control.

### init (2)

```swift title="Declaration"
public convenience init(
    value: Double = 0,
    step: Double = 0.1,
    min: Double = -.infinity,
    max: Double = .infinity,
)
```

Creates a number control with explicit values.

## Properties

### input

```swift title="Declaration"
public let input: InspectorElement
```

The input element.

### step

```swift title="Declaration"
public var step: Double
```

The step size.

### min

```swift title="Declaration"
public var min: Double
```

The minimum value.

### max

```swift title="Declaration"
public var max: Double
```

The maximum value.

## Methods

### commitInput

```swift title="Declaration"
public func commitInput()
```

Validates and clamps the input text, then dispatches a change event.

### handleDragMove

```swift title="Declaration"
public func handleDragMove(x: Double, y: Double)
```

Updates the drag state from pointer coordinates.

### handleDragEnd

```swift title="Declaration"
public func handleDragEnd()
```

Ends a drag operation.

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: Double) -> Self
```

Sets the numeric value.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> Double
```

Returns the parsed value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

