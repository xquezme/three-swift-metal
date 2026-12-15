---
title: "ControlsTouchAction"
sidebar_label: "ControlsTouchAction"
description: "The touch actions understood by the controls."
---

```swift title="Declaration"
public enum ControlsTouchAction: Int, Sendable, Equatable
```

The touch actions understood by the controls.

## Enumeration Cases

### rotate

```swift title="Declaration"
case rotate = 0
```

Rotate with one finger.

### pan

```swift title="Declaration"
case pan = 1
```

Pan with one finger.

### dollyPan

```swift title="Declaration"
case dollyPan = 2
```

Dolly and pan with two fingers.

### dollyRotate

```swift title="Declaration"
case dollyRotate = 3
```

Dolly and rotate with two fingers.

Defined in `Sources/ThreeControls/Core/ControlsEvents.swift` and module `ThreeControls`.

