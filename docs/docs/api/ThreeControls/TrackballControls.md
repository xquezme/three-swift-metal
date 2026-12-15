---
title: "TrackballControls"
sidebar_label: "TrackballControls"
description: "Controls similar to OrbitControls that do not maintain a constant camera"
---

```swift title="Declaration"
open class TrackballControls: Controls
```

Controls similar to `OrbitControls` that do not maintain a constant camera
up vector.

Orbiting over the north and south poles does not flip the camera to stay
right side up.

```js
const controls = new TrackballControls( camera, renderer.domElement );
controls.update();
```

```swift
let controls = TrackballControls(camera, host)
controls.update()
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates a trackball controls instance.

## Properties

### screen

```swift title="Declaration"
public var screen: ControlsRect = ControlsRect()
```

The properties of the screen, updated by `handleResize()`.

### rotateSpeed

```swift title="Declaration"
public var rotateSpeed: CGFloat = 1.0
```

The rotation speed.

### zoomSpeed

```swift title="Declaration"
public var zoomSpeed: CGFloat = 1.2
```

The zoom speed.

### panSpeed

```swift title="Declaration"
public var panSpeed: CGFloat = 0.3
```

The pan speed.

### rollSpeed

```swift title="Declaration"
public var rollSpeed: CGFloat = 1.0
```

The roll speed used for multi-touch roll.

### noRotate

```swift title="Declaration"
public var noRotate: Bool = false
```

Whether rotation is disabled.

### noZoom

```swift title="Declaration"
public var noZoom: Bool = false
```

Whether zooming is disabled.

### noPan

```swift title="Declaration"
public var noPan: Bool = false
```

Whether panning is disabled.

### multiTouchRoll

```swift title="Declaration"
public var multiTouchRoll: Bool = false
```

Whether a two-finger twist gesture rolls the camera around its view axis.

### staticMoving

```swift title="Declaration"
public var staticMoving: Bool = false
```

Whether damping is disabled.

### dynamicDampingFactor

```swift title="Declaration"
public var dynamicDampingFactor: CGFloat = 0.2
```

The damping intensity used when `staticMoving` is false.

### minDistance

```swift title="Declaration"
public var minDistance: CGFloat = 0
```

How far you can dolly in (perspective camera only).

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat = .infinity
```

How far you can dolly out (perspective camera only).

### minZoom

```swift title="Declaration"
public var minZoom: CGFloat = 0
```

How far you can zoom in (orthographic camera only).

### maxZoom

```swift title="Declaration"
public var maxZoom: CGFloat = .infinity
```

How far you can zoom out (orthographic camera only).

### keyCodes

```swift title="Declaration"
public var keyCodes: [String] = ["KeyA", "KeyS", "KeyD"]
```

The key codes for rotate, zoom, and pan interaction modes.

The first key selects rotation, the second zoom, and the third panning.
This is the `keyCodes` representation of Three.js `keys` array.

### target

```swift title="Declaration"
public var target: Vector3 = Vector3()
```

The focus point of the controls.

### keyState

```swift title="Declaration"
public var keyState: Int = ControlState.none.rawValue
```

The keyboard interaction mode.

### target0

```swift title="Declaration"
public var target0: Vector3 = Vector3()
```

The state saved by `reset()`.

### position0

```swift title="Declaration"
public var position0: Vector3 = Vector3()
```

The position saved by `reset()`.

### up0

```swift title="Declaration"
public var up0: Vector3 = Vector3()
```

The up vector saved by `reset()`.

### zoom0

```swift title="Declaration"
public var zoom0: CGFloat = 1
```

The zoom saved by `reset()`.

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

### handleResize

```swift title="Declaration"
public func handleResize()
```

Updates the screen bounds from the host viewport.

### update

```swift title="Declaration"
open override func update(_ delta: CGFloat = 0)
```

Updates the controls.

### reset

```swift title="Declaration"
public func reset()
```

Resets the controls to their initial state.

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
public func handlePointerCancel(_ event: ControlsPointerEvent)
```

Handles a pointer-cancel event.

### handleWheel

```swift title="Declaration"
public func handleWheel(_ event: ControlsWheelEvent)
```

Handles a wheel event.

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

Defined in `Sources/ThreeControls/Arcball/TrackballControls.swift` and module `ThreeControls`.

