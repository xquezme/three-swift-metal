---
title: "FlyControls"
sidebar_label: "FlyControls"
description: "Controls that enable navigation similar to fly modes in DCC tools."
---

```swift title="Declaration"
open class FlyControls: Controls
```

Controls that enable navigation similar to fly modes in DCC tools.

The camera can be freely transformed in 3D space without a target.

```js
const controls = new FlyControls( camera, renderer.domElement );
controls.movementSpeed = 1000;
controls.rollSpeed = Math.PI / 24;

function animate() {
	controls.update( delta );
	renderer.render( scene, camera );
}
```

```swift
let controls = FlyControls(camera, host)
controls.movementSpeed = 1000
controls.rollSpeed = .pi / 24

controls.update(1 / 60)
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates a fly controls instance.

## Properties

### movementSpeed

```swift title="Declaration"
public var movementSpeed: CGFloat = 1.0
```

The movement speed.

### rollSpeed

```swift title="Declaration"
public var rollSpeed: CGFloat = 0.005
```

The rotation speed.

### dragToLook

```swift title="Declaration"
public var dragToLook: Bool = false
```

Whether looking around requires a drag interaction.

### autoForward

```swift title="Declaration"
public var autoForward: Bool = false
```

Whether the camera automatically moves forward when initially translated.

### movementSpeedMultiplier

```swift title="Declaration"
public var movementSpeedMultiplier: CGFloat = 1
```

The temporary speed multiplier used while a shift key is held.

## Methods

### connect

```swift title="Declaration"
open override func connect(_ element: AnyObject)
```

### disconnect

```swift title="Declaration"
open override func disconnect()
```

### dispose

```swift title="Declaration"
open override func dispose()
```

### update

```swift title="Declaration"
open override func update(_ delta: CGFloat = 0)
```

Updates the camera for the given delta time in seconds.

### handleKeyDown

```swift title="Declaration"
public func handleKeyDown(_ event: ControlsKeyEvent)
```

Handles a key-down event.

### handleKeyUp

```swift title="Declaration"
public func handleKeyUp(_ event: ControlsKeyEvent)
```

Handles a key-up event.

### handlePointerDown

```swift title="Declaration"
public func handlePointerDown(_ event: ControlsPointerEvent)
```

Handles a pointer-down event.

### handlePointerMove

```swift title="Declaration"
public func handlePointerMove(_ event: ControlsPointerEvent)
```

Handles a pointer-move event.

### handlePointerUp

```swift title="Declaration"
public func handlePointerUp(_ event: ControlsPointerEvent)
```

Handles a pointer-up event.

### handlePointerCancel

```swift title="Declaration"
public func handlePointerCancel()
```

Handles a pointer-cancel event.

### handleContextMenu

```swift title="Declaration"
public func handleContextMenu()
```

Handles a context-menu event.

Defined in `Sources/ThreeControls/Navigation/FlyControls.swift` and module `ThreeControls`.

