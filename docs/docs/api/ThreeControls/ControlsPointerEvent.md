---
title: "ControlsPointerEvent"
sidebar_label: "ControlsPointerEvent"
description: "A platform-neutral pointer event delivered to controls."
---

```swift title="Declaration"
public struct ControlsPointerEvent: Sendable, Equatable
```

A platform-neutral pointer event delivered to controls.

Browser pointer events are translated into this value type before they
reach a control's handler methods.

## Initializers

### init

```swift title="Declaration"
public init(
    pointerId: Int = 0,
    pointerType: ControlsPointerType = .mouse,
    clientX: CGFloat = 0,
    clientY: CGFloat = 0,
    pageX: CGFloat? = nil,
    pageY: CGFloat? = nil,
    button: Int = -1,
    buttons: Int = 0,
    ctrlKey: Bool = false,
    metaKey: Bool = false,
    shiftKey: Bool = false,
    altKey: Bool = false,
    movementX: CGFloat = 0,
    movementY: CGFloat = 0,
)
```

## Properties

### pointerId

```swift title="Declaration"
public var pointerId: Int
```

The identifier of the pointer.

### pointerType

```swift title="Declaration"
public var pointerType: ControlsPointerType
```

The kind of pointer that produced the event.

### clientX

```swift title="Declaration"
public var clientX: CGFloat
```

The horizontal position relative to the viewport.

### clientY

```swift title="Declaration"
public var clientY: CGFloat
```

The vertical position relative to the viewport.

### pageX

```swift title="Declaration"
public var pageX: CGFloat
```

The horizontal position in document coordinates.

### pageY

```swift title="Declaration"
public var pageY: CGFloat
```

The vertical position in document coordinates.

### button

```swift title="Declaration"
public var button: Int
```

The button that changed state.

### buttons

```swift title="Declaration"
public var buttons: Int
```

The bitmask of buttons currently pressed.

### ctrlKey

```swift title="Declaration"
public var ctrlKey: Bool
```

Whether the control key was pressed.

### metaKey

```swift title="Declaration"
public var metaKey: Bool
```

Whether the meta key was pressed.

### shiftKey

```swift title="Declaration"
public var shiftKey: Bool
```

Whether the shift key was pressed.

### altKey

```swift title="Declaration"
public var altKey: Bool
```

Whether the alt key was pressed.

### movementX

```swift title="Declaration"
public var movementX: CGFloat
```

The horizontal movement since the previous event.

### movementY

```swift title="Declaration"
public var movementY: CGFloat
```

The vertical movement since the previous event.

Defined in `Sources/ThreeControls/Core/ControlsEvents.swift` and module `ThreeControls`.

