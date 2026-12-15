---
title: "InspectorEvent"
sidebar_label: "InspectorEvent"
description: "An event delivered to an inspector element."
---

```swift title="Declaration"
public final class InspectorEvent
```

An event delivered to an inspector element.

## Initializers

### init

```swift title="Declaration"
public init(type: String, value: Any? = nil)
```

Creates an event.

## Properties

### type

```swift title="Declaration"
public let type: String
```

The event type.

### value

```swift title="Declaration"
public var value: Any?
```

An optional event value.

### target

```swift title="Declaration"
public weak var target: InspectorElement?
```

The element that dispatched the event.

### currentTarget

```swift title="Declaration"
public weak var currentTarget: InspectorElement?
```

The element whose listener runs now.

### clientX

```swift title="Declaration"
public var clientX: Double = 0
```

The pointer horizontal position.

### clientY

```swift title="Declaration"
public var clientY: Double = 0
```

The pointer vertical position.

### pointerId

```swift title="Declaration"
public var pointerId: Int = 0
```

The pointer identifier.

### deltaY

```swift title="Declaration"
public var deltaY: Double = 0
```

The wheel vertical delta.

### pointerType

```swift title="Declaration"
public var pointerType: String = "mouse"
/// Whether the event bubbles to parent elements.
```

The pointer type.

### bubbles

```swift title="Declaration"
public var bubbles: Bool = true
```

### isStopped

```swift title="Declaration"
public var isStopped: Bool = false
```

Whether propagation stopped.

### defaultPrevented

```swift title="Declaration"
public var defaultPrevented: Bool = false
```

Whether the default action was prevented.

## Methods

### stopPropagation

```swift title="Declaration"
public func stopPropagation()
```

Stops event propagation.

### preventDefault

```swift title="Declaration"
public func preventDefault()
```

Marks the default action as prevented.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

