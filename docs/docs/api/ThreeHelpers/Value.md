---
title: "Value"
sidebar_label: "Value"
description: "The base class for inspector value controls."
---

```swift title="Declaration"
open class Value
```

The base class for inspector value controls.

```js
const control = new ValueString( { value: 'name' } );
control.addEventListener( 'change', ( { value } ) => console.log( value ) );
```

```swift
let control = ValueString(options: ValueStringOptions(value: "name"))
control.addEventListener("change") { value in print(value as Any) }
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a value control.

## Properties

### domElement

```swift title="Declaration"
public let domElement: InspectorElement
```

The control root element.

### isVisible

```swift title="Declaration"
public var isVisible: Bool = true
```

Whether the control is visible.

## Methods

### setValue

```swift title="Declaration"
open func setValue(_ val: Any?) -> Self
```

Sets the value and dispatches a change event.

### getValue

```swift title="Declaration"
open func getValue() -> Any?
```

Returns the current value.

### dispatchChange

```swift title="Declaration"
public func dispatchChange()
```

Dispatches a change event with the current value.

### onChange

```swift title="Declaration"
public func onChange(_ callback: @escaping (Any?) -> Void) -> Self
```

Registers the debounced change callback.

### debounce

```swift title="Declaration"
public func debounce(_ time: Double) -> Self
```

Sets the change debounce time in milliseconds.

### addEventListener

```swift title="Declaration"
public func addEventListener(_ type: String, _ listener: @escaping (Any?) -> Void) -> UUID
```

Adds an event listener and returns its token.

### removeEventListener

```swift title="Declaration"
public func removeEventListener(_ type: String, _ token: UUID)
```

Removes an event listener by token.

### show

```swift title="Declaration"
public func show() -> Self
```

Shows the control.

### hide

```swift title="Declaration"
public func hide() -> Self
```

Hides the control.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

