---
title: "MOUSE"
sidebar_label: "MOUSE"
description: "Mouse button and action identifiers mirroring the Three.js MOUSE constants."
---

```swift title="Declaration"
public enum MOUSE: Sendable
```

Mouse button and action identifiers mirroring the Three.js `MOUSE` constants.

```js
controls.mouseButtons.LEFT = THREE.MOUSE.ROTATE;
```

```swift
controls.mouseButtons.LEFT = MOUSE.ROTATE
```

## Properties

### LEFT

```swift title="Declaration"
public static let LEFT = 0
```

The left mouse button.

### MIDDLE

```swift title="Declaration"
public static let MIDDLE = 1
```

The middle mouse button.

### RIGHT

```swift title="Declaration"
public static let RIGHT = 2
```

The right mouse button.

### ROTATE

```swift title="Declaration"
public static let ROTATE = 0
```

Rotation action.

### DOLLY

```swift title="Declaration"
public static let DOLLY = 1
```

Dolly action.

### PAN

```swift title="Declaration"
public static let PAN = 2
```

Pan action.

Defined in `Sources/ThreeCore/Events/PointerConstants.swift` and module `ThreeCore`.

