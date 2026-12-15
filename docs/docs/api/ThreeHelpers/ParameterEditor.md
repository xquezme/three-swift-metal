---
title: "ParameterEditor"
sidebar_label: "ParameterEditor"
description: "A bound parameter editor returned by a parameters group."
---

```swift title="Declaration"
public final class ParameterEditor
```

A bound parameter editor returned by a parameters group.

## Properties

### control

```swift title="Declaration"
public let control: Value
```

The control.

### label

```swift title="Declaration"
public let label: InspectorValueSpan
```

The label span.

### item

```swift title="Declaration"
public let item: Item
```

The list row.

### infoIcon

```swift title="Declaration"
public private(set) var infoIcon: InspectorInfoIcon?
```

The info icon attached to the editor.

### domElement

```swift title="Declaration"
public var domElement: InspectorElement
```

The editor root element.

## Methods

### name

```swift title="Declaration"
public func name(_ name: String) -> Self
```

Sets the parameter label.

### info

```swift title="Declaration"
public func info(_ text: String) -> Self
```

Adds an info icon to the parameter.

### listen

```swift title="Declaration"
public func listen() -> Self
```

Keeps the control synchronized with the bound property.

### stopListening

```swift title="Declaration"
public func stopListening() -> Self
```

Stops synchronizing the control with the bound property.

### onChange

```swift title="Declaration"
public func onChange(_ callback: @escaping (Any?) -> Void) -> Self
```

Registers the debounced change callback.

### setValue

```swift title="Declaration"
public func setValue(_ value: Any?) -> Self
```

Sets the control value and dispatches a change event.

### getValue

```swift title="Declaration"
public func getValue() -> Any?
```

Returns the control value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

