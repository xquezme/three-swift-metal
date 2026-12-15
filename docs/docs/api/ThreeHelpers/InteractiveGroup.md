---
title: "InteractiveGroup"
sidebar_label: "InteractiveGroup"
description: "Groups interactive child objects and raycasts pointer events against them."
---

```swift title="Declaration"
public final class InteractiveGroup: Group
```

Groups interactive child objects and raycasts pointer events against them.

```js
const group = new InteractiveGroup();
group.listenToPointerEvents( renderer, camera );
```

```swift
let group = InteractiveGroup()
group.listenToPointerEvents(camera: camera)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### raycaster

```swift title="Declaration"
public let raycaster = Raycaster()
```

### camera

```swift title="Declaration"
public var camera: Camera?
```

### controllers

```swift title="Declaration"
public var controllers: [Object3D] = []
```

### lastIntersected

```swift title="Declaration"
public private(set) var lastIntersected: Object3D?
```

### lastUV

```swift title="Declaration"
public private(set) var lastUV: Vector2?
```

### lastEventType

```swift title="Declaration"
public private(set) var lastEventType: String?
```

### listening

```swift title="Declaration"
public private(set) var listening = false
```

## Methods

### onPointerEvent

```swift title="Declaration"
public func onPointerEvent(_ x: CGFloat, _ y: CGFloat, type: String = "click") -> Object3D?
```

Raycasts normalized pointer coordinates and records the first hit.

### listenToPointerEvents

```swift title="Declaration"
public func listenToPointerEvents(camera: Camera)
```

Marks the group as listening for pointer gestures from the given camera.

### disconnectPointerEvents

```swift title="Declaration"
public func disconnectPointerEvents()
```

Stops pointer gesture tracking.

### listenToXRControllerEvents

```swift title="Declaration"
public func listenToXRControllerEvents(_ controller: Object3D)
```

Registers an XR controller for raycast gestures.

### disconnectXrControllerEvents

```swift title="Declaration"
public func disconnectXrControllerEvents(_ controller: Object3D)
```

Removes a registered XR controller.

### disconnect

```swift title="Declaration"
public func disconnect()
```

Stops tracking pointer and controller events and clears state.

Defined in `Sources/ThreeHelpers/Geometry/InteractiveGroup.swift` and module `ThreeHelpers`.

