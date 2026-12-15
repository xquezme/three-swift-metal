---
title: "ControlsWheelEvent"
sidebar_label: "ControlsWheelEvent"
description: "A platform-neutral wheel event delivered to controls."
---

```swift title="Declaration"
public struct ControlsWheelEvent: Sendable, Equatable
```

A platform-neutral wheel event delivered to controls.

Browser wheel events are translated into this value type before they reach
a control's `handleWheel(_:)` method.

## Initializers

### init

```swift title="Declaration"
public init(
    clientX: Float = 0,
    clientY: Float = 0,
    deltaX: Float = 0,
    deltaY: Float = 0,
    deltaMode: ControlsWheelDeltaMode = .pixel,
    ctrlKey: Bool = false,
    metaKey: Bool = false,
    shiftKey: Bool = false,
    altKey: Bool = false
)
```

## Properties

### clientX

```swift title="Declaration"
public var clientX: Float
```

The horizontal position relative to the viewport.

### clientY

```swift title="Declaration"
public var clientY: Float
```

The vertical position relative to the viewport.

### deltaX

```swift title="Declaration"
public var deltaX: Float
```

The horizontal scroll amount.

### deltaY

```swift title="Declaration"
public var deltaY: Float
```

The vertical scroll amount.

### deltaMode

```swift title="Declaration"
public var deltaMode: ControlsWheelDeltaMode
```

The unit of the scroll deltas.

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

Defined in `Sources/ThreeControls/ControlsEvents.swift` and module `ThreeControls`.

