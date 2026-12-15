---
title: "ControlsHost"
sidebar_label: "ControlsHost"
description: "A platform view that controls use for sizing, pointer capture, cursor style,"
---

```swift title="Declaration"
public protocol ControlsHost: AnyObject
```

A platform view that controls use for sizing, pointer capture, cursor style,
and pointer lock.

The host replaces the browser DOM element. Controls never attach native
event listeners; the application translates platform events into
`ControlsPointerEvent`, `ControlsWheelEvent`, and `ControlsKeyEvent` values
and forwards them to the control's handler methods.

## Properties

### bounds

```swift title="Declaration"
var bounds: ControlsRect
```

The visible bounds of the host in viewport coordinates.

### isPointerLocked

```swift title="Declaration"
var isPointerLocked: Bool
```

Whether the host currently holds the pointer lock.

### clientWidth

```swift title="Declaration"
public var clientWidth: CGFloat
```

The width of the host viewport.

### clientHeight

```swift title="Declaration"
public var clientHeight: CGFloat
```

The height of the host viewport.

### isPointerLocked (2)

```swift title="Declaration"
public var isPointerLocked: Bool
```

## Methods

### setCursor

```swift title="Declaration"
func setCursor(_ cursor: String)
```

Updates the cursor shown over the host.

### setPointerCapture

```swift title="Declaration"
func setPointerCapture(_ pointerId: Int)
```

Captures pointer input for the given pointer.

### releasePointerCapture

```swift title="Declaration"
func releasePointerCapture(_ pointerId: Int)
```

Releases captured pointer input for the given pointer.

### requestPointerLock

```swift title="Declaration"
func requestPointerLock(unadjustedMovement: Bool)
```

Requests pointer lock, optionally disabling system mouse acceleration.

### exitPointerLock

```swift title="Declaration"
func exitPointerLock()
```

Releases pointer lock.

### setCursor (2)

```swift title="Declaration"
public func setCursor(_ cursor: String)
```

### setPointerCapture (2)

```swift title="Declaration"
public func setPointerCapture(_ pointerId: Int)
```

### releasePointerCapture (2)

```swift title="Declaration"
public func releasePointerCapture(_ pointerId: Int)
```

### requestPointerLock (2)

```swift title="Declaration"
public func requestPointerLock(unadjustedMovement: Bool)
```

### exitPointerLock (2)

```swift title="Declaration"
public func exitPointerLock()
```

Defined in `Sources/ThreeControls/Core/ControlsEvents.swift` and module `ThreeControls`.

