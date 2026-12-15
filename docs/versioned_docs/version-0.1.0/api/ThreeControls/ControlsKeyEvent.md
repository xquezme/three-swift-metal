---
title: "ControlsKeyEvent"
sidebar_label: "ControlsKeyEvent"
description: "A platform-neutral keyboard event delivered to controls."
---

```swift title="Declaration"
public struct ControlsKeyEvent: Sendable, Equatable
```

A platform-neutral keyboard event delivered to controls.

Browser keyboard events are translated into this value type before they
reach a control's key handler methods.

## Initializers

### init

```swift title="Declaration"
public init(
    key: String = "",
    code: String = "",
    ctrlKey: Bool = false,
    metaKey: Bool = false,
    shiftKey: Bool = false,
    altKey: Bool = false
)
```

## Properties

### key

```swift title="Declaration"
public var key: String
```

The key value, such as `"ArrowUp"` or `"Control"`.

### code

```swift title="Declaration"
public var code: String
```

The physical key code, such as `"KeyW"` or `"ArrowLeft"`.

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

