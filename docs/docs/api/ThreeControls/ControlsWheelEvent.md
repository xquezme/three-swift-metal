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

## Properties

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

### deltaX

```swift title="Declaration"
public var deltaX: CGFloat
```

The horizontal scroll amount.

### deltaY

```swift title="Declaration"
public var deltaY: CGFloat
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

Defined in `Sources/ThreeControls/Core/ControlsEvents.swift` and module `ThreeControls`.

