---
title: "WebXRController"
sidebar_label: "WebXRController"
description: "A controller with target-ray, grip, and hand coordinate spaces."
---

```swift title="Declaration"
public final class WebXRController
```

A controller with target-ray, grip, and hand coordinate spaces.

```js
const controller = new THREE.WebXRController();
const grip = controller.getGripSpace();
```

```swift
let controller = WebXRController()
let grip = controller.getGripSpace()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### getHandSpace

```swift title="Declaration"
public func getHandSpace() -> WebXRControllerSpace
```

Returns the hand space group, creating it on demand.

### getTargetRaySpace

```swift title="Declaration"
public func getTargetRaySpace() -> WebXRControllerSpace
```

Returns the target ray space group, creating it on demand.

### getGripSpace

```swift title="Declaration"
public func getGripSpace() -> WebXRControllerSpace
```

Returns the grip space group, creating it on demand.

### dispatchEvent

```swift title="Declaration"
public func dispatchEvent(_ event: Event) -> WebXRController
```

Dispatches an event to every created controller space.

### connect

```swift title="Declaration"
public func connect(_ inputSource: WebXRInputSource? = nil) -> WebXRController
```

Connects the controller to an input source and dispatches a connected event.

### disconnect

```swift title="Declaration"
public func disconnect(_ inputSource: WebXRInputSource? = nil) -> WebXRController
```

Disconnects the controller and hides its spaces.

### update

```swift title="Declaration"
public func update(_ inputSource: WebXRInputSource?) -> WebXRController
```

Updates the controller spaces from an input source pose.

Defined in `Sources/ThreeObjects/XR/WebXRController.swift` and module `ThreeObjects`.

