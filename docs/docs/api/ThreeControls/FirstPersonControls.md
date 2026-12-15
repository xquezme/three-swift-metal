---
title: "FirstPersonControls"
sidebar_label: "FirstPersonControls"
description: "An alternative implementation of FlyControls for first person movement."
---

```swift title="Declaration"
open class FirstPersonControls: Controls
```

An alternative implementation of `FlyControls` for first person movement.

```js
const controls = new FirstPersonControls( camera, renderer.domElement );
controls.movementSpeed = 1000;
controls.lookSpeed = 0.1;

function animate() {
	controls.update( delta );
	renderer.render( scene, camera );
}
```

```swift
let controls = FirstPersonControls(camera, host)
controls.movementSpeed = 1000
controls.lookSpeed = 0.1

controls.update(1 / 60)
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates a first person controls instance.

## Properties

### movementSpeed

```swift title="Declaration"
public var movementSpeed: CGFloat = 1.0
```

The movement speed.

### lookSpeed

```swift title="Declaration"
public var lookSpeed: CGFloat = 0.005
```

The look around speed.

### activeLook

```swift title="Declaration"
public var activeLook: Bool = true
```

Whether look input is active.

### dampingFactor

```swift title="Declaration"
public var dampingFactor: CGFloat = 0.1
```

How quickly movement and look velocity catches up to input.

### lookVertical

```swift title="Declaration"
public var lookVertical: Bool = true
```

Whether vertical look is enabled.

### autoForward

```swift title="Declaration"
public var autoForward: Bool = false
```

Whether the camera automatically moves forward.

### heightSpeed

```swift title="Declaration"
public var heightSpeed: Bool = false
```

Whether the camera height influences forward movement speed.

### heightCoef

```swift title="Declaration"
public var heightCoef: CGFloat = 1.0
```

How much faster the camera moves near `heightMax`.

### heightMin

```swift title="Declaration"
public var heightMin: CGFloat = 0.0
```

Lower camera height limit used for movement speed adjustment.

### heightMax

```swift title="Declaration"
public var heightMax: CGFloat = 1.0
```

Upper camera height limit used for movement speed adjustment.

### constrainVertical

```swift title="Declaration"
public var constrainVertical: Bool = false
```

Whether vertical look is constrained by `verticalMin` and `verticalMax`.

### verticalMin

```swift title="Declaration"
public var verticalMin: CGFloat = 0
```

Lower vertical look limit in radians.

### verticalMax

```swift title="Declaration"
public var verticalMax: CGFloat = .pi
```

Upper vertical look limit in radians.

### mouseDragOn

```swift title="Declaration"
public var mouseDragOn: Bool = false
```

Whether a pointer is currently pressed.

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

### lookAt

```swift title="Declaration"
public func lookAt(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

Rotates the camera toward the given target position.

### lookAt (2)

```swift title="Declaration"
public func lookAt(_ vector: Vector3) -> Self
```

Rotates the camera toward the given target position.

### update

```swift title="Declaration"
open override func update(_ delta: CGFloat = 0)
```

Updates the camera for the given delta time in seconds.

### handleResize

```swift title="Declaration"
public func handleResize()
```

### handlePointerDown

```swift title="Declaration"
public func handlePointerDown(_ event: ControlsPointerEvent)
```

Handles a pointer-down event.

### handlePointerUp

```swift title="Declaration"
public func handlePointerUp(_ event: ControlsPointerEvent)
```

Handles a pointer-up event.

### handlePointerCancel

```swift title="Declaration"
public func handlePointerCancel(_ event: ControlsPointerEvent)
```

Handles a pointer-cancel event.

### handlePointerMove

```swift title="Declaration"
public func handlePointerMove(_ event: ControlsPointerEvent)
```

Handles a pointer-move event.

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

### handleContextMenu

```swift title="Declaration"
public func handleContextMenu()
```

Handles a context-menu event.

Defined in `Sources/ThreeControls/Navigation/FirstPersonControls.swift` and module `ThreeControls`.

