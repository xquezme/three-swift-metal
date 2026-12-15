---
title: "PointerLockControls"
sidebar_label: "PointerLockControls"
description: "Controls for first person 3D games using a pointer lock model."
---

```swift title="Declaration"
open class PointerLockControls: Controls
```

Controls for first person 3D games using a pointer lock model.

```js
const controls = new PointerLockControls( camera, document.body );
controls.addEventListener( 'lock', function () {
	menu.style.display = 'none';
} );
```

```swift
let controls = PointerLockControls(camera, host)
controls.addEventListener("lock") { event in
    // update menu visibility
}
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates a pointer lock controls instance.

## Properties

### isLocked

```swift title="Declaration"
public var isLocked: Bool = false
```

Whether the controls are locked.

### minPolarAngle

```swift title="Declaration"
public var minPolarAngle: CGFloat = 0
```

Camera pitch lower limit in radians.

### maxPolarAngle

```swift title="Declaration"
public var maxPolarAngle: CGFloat = .pi
```

Camera pitch upper limit in radians.

### pointerSpeed

```swift title="Declaration"
public var pointerSpeed: CGFloat = 1.0
```

Multiplier for how much pointer movement influences camera rotation.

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

### getObject

```swift title="Declaration"
public func getObject() -> Object3D
```

Returns the object managed by the controls.

### getDirection

```swift title="Declaration"
public func getDirection(_ target: inout Vector3) -> Vector3
```

Returns the look direction of the camera.

### getDirection (2)

```swift title="Declaration"
public func getDirection() -> Vector3
```

Returns the look direction of the camera.

### moveForward

```swift title="Declaration"
public func moveForward(_ distance: CGFloat)
```

Moves the camera forward parallel to the xz-plane.

### moveRight

```swift title="Declaration"
public func moveRight(_ distance: CGFloat)
```

Moves the camera sideways parallel to the xz-plane.

### lock

```swift title="Declaration"
public func lock(unadjustedMovement: Bool = false)
```

Requests pointer lock on the host.

### unlock

```swift title="Declaration"
public func unlock()
```

Releases pointer lock on the host.

### handlePointerMove

```swift title="Declaration"
public func handlePointerMove(_ event: ControlsPointerEvent)
```

Handles a pointer-move event with pointer lock movement deltas.

### handleMouseMove

```swift title="Declaration"
public func handleMouseMove(_ event: ControlsPointerEvent)
```

Handles a mouse-move event with pointer lock movement deltas.

### handlePointerLockChange

```swift title="Declaration"
public func handlePointerLockChange()
```

Handles a pointer lock state change.

### handlePointerLockChange (2)

```swift title="Declaration"
public func handlePointerLockChange(_ locked: Bool)
```

Handles a pointer lock state change with an explicit locked state.

### handlePointerLockError

```swift title="Declaration"
public func handlePointerLockError()
```

Handles a pointer lock error.

Defined in `Sources/ThreeControls/Navigation/PointerLockControls.swift` and module `ThreeControls`.

