---
title: "ValueSelect"
sidebar_label: "ValueSelect"
description: "A select dropdown control."
---

```swift title="Declaration"
public final class ValueSelect: Value
```

A select dropdown control.

```js
const select = new ValueSelect( { options: [ 'A', 'B' ], value: 'A' } );
```

```swift
let select = ValueSelect(options: ValueSelectConfiguration(options: ["A", "B"], value: "A"))
```

## Initializers

### init

```swift title="Declaration"
public init(options: ValueSelectConfiguration = ValueSelectConfiguration())
```

Creates a select control.

### init (2)

```swift title="Declaration"
public convenience init(options: ValueSelectOptions = .list([]), value: String = "")
```

Creates a select control with options.

## Properties

### options

```swift title="Declaration"
public let options: ValueSelectOptions
```

The original options.

### select

```swift title="Declaration"
public let select: InspectorElement
```

The select element.

## Methods

### setValue

```swift title="Declaration"
public override func setValue(_ val: Any?) -> Self
```

### setValue (2)

```swift title="Declaration"
public func setValue(_ val: String) -> Self
```

Sets the selected value.

### getValue

```swift title="Declaration"
public override func getValue() -> Any?
```

### getValue (2)

```swift title="Declaration"
public func getValue() -> String?
```

Returns the selected value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

