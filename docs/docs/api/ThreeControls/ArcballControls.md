---
title: "ArcballControls"
sidebar_label: "ArcballControls"
description: "Controls that transform the camera with a virtual trackball."
---

```swift title="Declaration"
open class ArcballControls: Controls
```

Controls that transform the camera with a virtual trackball.

Arcball controls map pointer positions onto a virtual trackball surface:
dragging rotates the camera around the trackball center, right-dragging or
control-dragging pans, and the wheel zooms. Pointer positions, mouse
bindings, and camera state follow the Three.js add-on model.

Dispatches `start`, `change`, and `end` events through `EventDispatcher`.

```js
const controls = new ArcballControls( camera, renderer.domElement, scene );
controls.addEventListener( 'change', function () {
	renderer.render( scene, camera );
} );
```

```swift
let controls = ArcballControls(camera, host, scene)
controls.addEventListener("change") { _ in
    renderer.render(scene, camera)
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ camera: Camera,
    _ host: (any ControlsHost)? = nil,
    _ scene: Scene? = nil,
)
```

Creates arcball controls for the given camera.

The optional host supplies viewport bounds and pointer capture. When a
scene is provided, the trackball gizmos are added to it.

## Properties

### scene

```swift title="Declaration"
public var scene: Scene?
```

The scene rendered by the camera, used to display the trackball gizmos.

### target

```swift title="Declaration"
public var target: Vector3 = Vector3()
```

The focus point of the controls and center of the virtual trackball.

### radiusFactor

```swift title="Declaration"
public var radiusFactor: CGFloat = 0.67
```

The size of the gizmo relative to the screen.

### mouseActions

```swift title="Declaration"
public var mouseActions: [ArcballMouseAction] = []
```

The mouse and wheel action assignments.

### focusAnimationTime

```swift title="Declaration"
public var focusAnimationTime: CGFloat = 500
```

The duration of focus animations in milliseconds.

### adjustNearFar

```swift title="Declaration"
public var adjustNearFar: Bool = false
```

Whether the camera near and far planes are adjusted during zoom.

### scaleFactor

```swift title="Declaration"
public var scaleFactor: CGFloat = 1.1
```

The scaling factor used when zooming.

### dampingFactor

```swift title="Declaration"
public var dampingFactor: CGFloat = 25
```

The damping inertia used when animations are enabled.

### wMax

```swift title="Declaration"
public var wMax: CGFloat = 20
```

The maximum angular velocity allowed at the start of a rotation animation.

### enableAnimations

```swift title="Declaration"
public var enableAnimations: Bool = true
```

Whether rotation damping and focus animations are enabled.

### enableGrid

```swift title="Declaration"
public var enableGrid: Bool = false
```

Whether a grid is shown during panning.

### cursorZoom

```swift title="Declaration"
public var cursorZoom: Bool = false
```

Whether zooming is centered on the cursor.

### minFov

```swift title="Declaration"
public var minFov: CGFloat = 5
```

The minimum field of view in degrees.

### maxFov

```swift title="Declaration"
public var maxFov: CGFloat = 90
```

The maximum field of view in degrees.

### rotateSpeed

```swift title="Declaration"
public var rotateSpeed: CGFloat = 1
```

The speed of rotation.

### enablePan

```swift title="Declaration"
public var enablePan: Bool = true
```

Whether camera panning is enabled.

### enableRotate

```swift title="Declaration"
public var enableRotate: Bool = true
```

Whether camera rotation is enabled.

### enableZoom

```swift title="Declaration"
public var enableZoom: Bool = true
```

Whether camera zooming is enabled.

### enableGizmos

```swift title="Declaration"
public var enableGizmos: Bool = true
```

Whether trackball gizmos are enabled.

### enableFocus

```swift title="Declaration"
public var enableFocus: Bool = true
```

Whether focusing on a double tap is enabled.

### minDistance

```swift title="Declaration"
public var minDistance: CGFloat = 0
```

The minimum distance between the camera and the trackball center.

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat = .infinity
```

The maximum distance between the camera and the trackball center.

### minZoom

```swift title="Declaration"
public var minZoom: CGFloat = 0
```

The minimum orthographic zoom.

### maxZoom

```swift title="Declaration"
public var maxZoom: CGFloat = .infinity
```

The maximum orthographic zoom.

## Methods

### connect

```swift title="Declaration"
open override func connect(_ element: AnyObject)
```

Connects the controls to the given host element.

### disconnect

```swift title="Declaration"
open override func disconnect()
```

Disconnects the controls from their host element and resets input state.

### dispose

```swift title="Declaration"
open override func dispose()
```

Disconnects the controls, removes the gizmos from the scene, and disposes
their resources.

### setCamera

```swift title="Declaration"
public func setCamera(_ camera: Camera)
```

Sets the camera to be controlled and captures its initial state.

### getRaycaster

```swift title="Declaration"
public func getRaycaster() -> Raycaster
```

Returns the raycaster used for interactions.

### setGizmosVisible

```swift title="Declaration"
public func setGizmosVisible(_ value: Bool)
```

Sets the visibility of the trackball gizmos.

### setTbRadius

```swift title="Declaration"
public func setTbRadius(_ value: CGFloat)
```

Sets the trackball radius factor and updates the gizmo geometry.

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

### update

```swift title="Declaration"
open override func update(_ delta: CGFloat = 0)
```

Updates the controls, synchronizing the trackball center and camera.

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

### handlePointerCancel (2)

```swift title="Declaration"
public func handlePointerCancel()
```

Handles a pointer-cancel event without event coordinates.

### handleWheel

```swift title="Declaration"
public func handleWheel(_ event: ControlsWheelEvent)
```

Handles a wheel event.

### handleContextMenu

```swift title="Declaration"
public func handleContextMenu()
```

Handles a context-menu event.

### handleResize

```swift title="Declaration"
public func handleResize()
```

Recomputes the gizmo geometry for the current host size.

### setMouseAction

```swift title="Declaration"
public func setMouseAction(_ operation: String, mouse: Int, key: String? = nil) -> Bool
```

Assigns an operation to a mouse button and optional modifier.

### setMouseAction (2)

```swift title="Declaration"
public func setMouseAction(_ operation: String, mouse: String, key: String? = nil) -> Bool
```

Assigns an operation to a mouse binding or `"WHEEL"`.

### unsetMouseAction

```swift title="Declaration"
public func unsetMouseAction(mouse: Int, key: String? = nil) -> Bool
```

Removes the mouse action assigned to a button and optional modifier.

### unsetMouseAction (2)

```swift title="Declaration"
public func unsetMouseAction(mouse: String, key: String? = nil) -> Bool
```

Removes the mouse action assigned to a binding or `"WHEEL"`.

Defined in `Sources/ThreeControls/Arcball/ArcballControls.swift` and module `ThreeControls`.

