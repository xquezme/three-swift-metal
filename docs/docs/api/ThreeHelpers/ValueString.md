---
title: "ValueString"
sidebar_label: "ValueString"
description: "A text input control."
---

```swift title="Declaration"
public final class ValueString: Value
```

A text input control.

```js
const input = new ValueString( { value: 'name' } );
```

```swift
let input = ValueString(options: ValueStringOptions(value: "name"))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueStringOptions = ValueStringOptions())
```

Creates a string control.

### init (2)

```swift title="Declaration"
public convenience init(value: String)
```

Creates a string control with an initial value.

## Properties

### input

```swift title="Declaration"
public let input: InspectorElement
```

The text input element.

## Methods

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: String) -> Self
```

Sets the text value.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> String
```

Returns the text value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

