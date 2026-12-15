---
title: "ValueColor"
sidebar_label: "ValueColor"
description: "A color picker control."
---

```swift title="Declaration"
public final class ValueColor: Value
```

A color picker control.

```js
const color = new ValueColor( { value: '#ff0000' } );
```

```swift
let color = ValueColor(options: ValueColorOptions(value: "#ff0000"))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueColorOptions = ValueColorOptions())
```

Creates a color control.

### init (2)

```swift title="Declaration"
public convenience init(value: Color)
```

Creates a color control with a Color value.

### init (3)

```swift title="Declaration"
public convenience init(value: Int)
```

Creates a color control with an integer hex value.

### init (4)

```swift title="Declaration"
public convenience init(value: String)
```

Creates a color control with a string value.

## Properties

### colorInput

```swift title="Declaration"
public let colorInput: InspectorElement
```

The color input element.

### colorValue

```swift title="Declaration"
public var colorValue: InspectorColorValue
```

The current color representation.

## Methods

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: Color) -> Self
```

Sets the color from a Color value.

### setValue (3)

```swift title="Declaration"
public func setValue(_ val: Int) -> Self
```

Sets the color from an integer hex value.

### setValue (4)

```swift title="Declaration"
public func setValue(_ val: String) -> Self
```

Sets the color from a CSS string.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> Int
```

Returns the integer hex value.

### getColor

```swift title="Declaration"
public func getColor() -> Color
```

Returns the color as a Three.js color value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

