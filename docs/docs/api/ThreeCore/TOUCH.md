---
title: "TOUCH"
sidebar_label: "TOUCH"
description: "Touch action identifiers mirroring the Three.js TOUCH constants."
---

```swift title="Declaration"
public enum TOUCH: Sendable
```

Touch action identifiers mirroring the Three.js `TOUCH` constants.

```js
controls.touches.ONE = THREE.TOUCH.ROTATE;
```

```swift
controls.touches.ONE = TOUCH.ROTATE
```

## Properties

### ROTATE

```swift title="Declaration"
public static let ROTATE = 0
```

One-finger rotation.

### PAN

```swift title="Declaration"
public static let PAN = 1
```

One-finger pan.

### DOLLY_PAN

```swift title="Declaration"
public static let DOLLY_PAN = 2
```

Two-finger dolly and pan.

### DOLLY_ROTATE

```swift title="Declaration"
public static let DOLLY_ROTATE = 3
```

Two-finger dolly and rotate.

Defined in `Sources/ThreeCore/Events/PointerConstants.swift` and module `ThreeCore`.

