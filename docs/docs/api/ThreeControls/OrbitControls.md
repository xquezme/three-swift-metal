---
title: "OrbitControls"
sidebar_label: "OrbitControls"
description: "Orbit controls allow the camera to orbit around a target."
---

```swift title="Declaration"
open class OrbitControls: Controls
```

Orbit controls allow the camera to orbit around a target.

Orbit controls perform orbiting, dollying (zooming), and panning. Unlike
`TrackballControls`, they maintain the camera's up direction.

- Orbit: Left mouse / touch: one-finger move.
- Zoom: Middle mouse, or mouse wheel / touch: two-finger spread or squish.
- Pan: Right mouse, or left mouse + ctrl/meta/shift, or arrow keys / touch:
  two-finger move.

Dispatches `change` (and its `objectChange` alias), `start`, and `end`
events through `EventDispatcher`.

```js
const controls = new OrbitControls( camera, renderer.domElement );
camera.position.set( 0, 20, 100 );
controls.update();
```

```swift
let controls = OrbitControls(camera, host)
camera.position.set(0, 20, 100)
controls.update()
```

## Initializers

### init

```swift title="Declaration"
public init(_ object: Object3D, _ host: (any ControlsHost)? = nil)
```

Creates an orbit controls instance.

The optional host supplies viewport bounds, pointer capture, cursor
updates, and key listener storage. Events are delivered through the
explicit handler methods.

## Properties

### target

```swift title="Declaration"
public var target: Vector3 = Vector3()
```

The focus point of the controls, the object orbits around this.

### cursor

```swift title="Declaration"
public var cursor: Vector3 = Vector3()
```

The focus point of the `minTargetRadius` and `maxTargetRadius` limits.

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

### minTargetRadius

```swift title="Declaration"
public var minTargetRadius: CGFloat = 0
```

How close you can get the target to the 3D cursor.

### maxTargetRadius

```swift title="Declaration"
public var maxTargetRadius: CGFloat = .infinity
```

How far you can move the target from the 3D cursor.

### minPolarAngle

```swift title="Declaration"
public var minPolarAngle: CGFloat = 0
```

How far you can orbit vertically, lower limit, in radians.

### maxPolarAngle

```swift title="Declaration"
public var maxPolarAngle: CGFloat = .pi
```

How far you can orbit vertically, upper limit, in radians.

### minAzimuthAngle

```swift title="Declaration"
public var minAzimuthAngle: CGFloat = -.infinity
```

How far you can orbit horizontally, lower limit, in radians.

### maxAzimuthAngle

```swift title="Declaration"
public var maxAzimuthAngle: CGFloat = .infinity
```

How far you can orbit horizontally, upper limit, in radians.

### enableDamping

```swift title="Declaration"
public var enableDamping: Bool = false
```

Whether damping (inertia) is enabled.

### dampingFactor

```swift title="Declaration"
public var dampingFactor: CGFloat = 0.05
```

The damping inertia used when `enableDamping` is true.

### enableZoom

```swift title="Declaration"
public var enableZoom: Bool = true
```

Whether zooming (dollying) is enabled.

### zoomSpeed

```swift title="Declaration"
public var zoomSpeed: CGFloat = 1.0
```

The speed of zooming and dollying.

### enableRotate

```swift title="Declaration"
public var enableRotate: Bool = true
```

Whether horizontal and vertical rotation is enabled.

### rotateSpeed

```swift title="Declaration"
public var rotateSpeed: CGFloat = 1.0
```

The speed of rotation.

### keyRotateSpeed

```swift title="Declaration"
public var keyRotateSpeed: CGFloat = 1.0
```

How fast the camera rotates when the keyboard is used.

### enablePan

```swift title="Declaration"
public var enablePan: Bool = true
```

Whether camera panning is enabled.

### panSpeed

```swift title="Declaration"
public var panSpeed: CGFloat = 1.0
```

The speed of panning.

### screenSpacePanning

```swift title="Declaration"
public var screenSpacePanning: Bool = true
```

Whether panning moves the camera in screen space.

### keyPanSpeed

```swift title="Declaration"
public var keyPanSpeed: CGFloat = 7.0
```

How fast the camera pans when the keyboard is used, in pixels per keypress.

### zoomToCursor

```swift title="Declaration"
public var zoomToCursor: Bool = false
```

Whether zooming targets the cursor position.

### autoRotate

```swift title="Declaration"
public var autoRotate: Bool = false
```

Whether the camera rotates around the target automatically.

### autoRotateSpeed

```swift title="Declaration"
public var autoRotateSpeed: CGFloat = 2.0
```

How fast the camera rotates around the target when `autoRotate` is true.

### cursorStyle

```swift title="Declaration"
public var cursorStyle: String = "auto"
```

The visual representation of the cursor, either `"auto"` or `"grab"`.

### target0

```swift title="Declaration"
public var target0: Vector3 = Vector3()
```

The target position used by `saveState()` and `reset()`.

### position0

```swift title="Declaration"
public var position0: Vector3 = Vector3()
```

The object position used by `saveState()` and `reset()`.

### zoom0

```swift title="Declaration"
public var zoom0: CGFloat = 1
```

The zoom used by `saveState()` and `reset()`.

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

### getPolarAngle

```swift title="Declaration"
public func getPolarAngle() -> CGFloat
```

Returns the current vertical rotation in radians.

### getAzimuthalAngle

```swift title="Declaration"
public func getAzimuthalAngle() -> CGFloat
```

Returns the current horizontal rotation in radians.

### getDistance

```swift title="Declaration"
public func getDistance() -> CGFloat
```

Returns the distance from the camera to the target.

### listenToKeyEvents

```swift title="Declaration"
public func listenToKeyEvents(_ domElement: AnyObject)
```

Adds key handling for the given host element.

### stopListenToKeyEvents

```swift title="Declaration"
public func stopListenToKeyEvents()
```

Removes key handling previously enabled with `listenToKeyEvents(_:)`.

### saveState

```swift title="Declaration"
public func saveState()
```

Saves the current state of the controls for `reset()`.

### reset

```swift title="Declaration"
public func reset()
```

Resets the controls to the state saved by `saveState()` or the initial state.

### pan

```swift title="Declaration"
public func pan(_ deltaX: CGFloat, _ deltaY: CGFloat)
```

Programmatically pans the camera by pixel deltas.

### dollyIn

```swift title="Declaration"
public func dollyIn(_ dollyScale: CGFloat)
```

Programmatically dollies in by the given scale factor.

### dollyOut

```swift title="Declaration"
public func dollyOut(_ dollyScale: CGFloat)
```

Programmatically dollies out by the given scale factor.

### rotateLeft

```swift title="Declaration"
public func rotateLeft(_ angle: CGFloat)
```

Programmatically rotates the camera left around the vertical axis.

### rotateUp

```swift title="Declaration"
public func rotateUp(_ angle: CGFloat)
```

Programmatically rotates the camera up around the horizontal axis.

### update

```swift title="Declaration"
open override func update(_ delta: CGFloat = 0)
```

Updates the controls for a simulation step.

Passing `0` (including the no-argument call) uses the per-frame
auto-rotation increment; pass `deltaTime` explicitly for frame-rate
independent auto-rotation.

### update (2)

```swift title="Declaration"
public func update(deltaTime: CGFloat?) -> Bool
```

Updates the controls with an explicit delta time in seconds.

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

Handles a pointer-up or pointer-cancel event.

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

Key panning is active after `listenToKeyEvents(_:)` has been called and
is stopped by `stopListenToKeyEvents()`.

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

Defined in `Sources/ThreeControls/Navigation/OrbitControls.swift` and module `ThreeControls`.

