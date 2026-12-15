---
title: "WebXRControllerSpace"
sidebar_label: "WebXRControllerSpace"
description: "A group representing one coordinate space of an XR controller."
---

```swift title="Declaration"
public final class WebXRControllerSpace: Group
```

A group representing one coordinate space of an XR controller.

## Properties

### joints

```swift title="Declaration"
public var joints: [String: Group] = [:]
```

Hand joint groups keyed by joint name.

### inputState

```swift title="Declaration"
public var inputState = WebXRInputState()
```

Pinch and gesture input state.

### hasLinearVelocity

```swift title="Declaration"
public var hasLinearVelocity = false
```

Whether linear velocity data is available.

### linearVelocity

```swift title="Declaration"
public var linearVelocity = Vector3()
```

The latest linear velocity.

### hasAngularVelocity

```swift title="Declaration"
public var hasAngularVelocity = false
```

Whether angular velocity data is available.

### angularVelocity

```swift title="Declaration"
public var angularVelocity = Vector3()
```

The latest angular velocity.

### eventsEnabled

```swift title="Declaration"
public var eventsEnabled = false
```

Whether grip update events are dispatched.

### jointRadius

```swift title="Declaration"
public var jointRadius: CGFloat = 0
```

The joint radius for hand joint spaces.

### jointName

```swift title="Declaration"
public var jointName = ""
/// The handedness label of the input source (`"left"`, `"right"`, or `"none"`).
```

The Three.js joint name for hand joint spaces.

### handedness

```swift title="Declaration"
public var handedness = "none"
}
```

Defined in `Sources/ThreeObjects/XR/WebXRController.swift` and module `ThreeObjects`.

