---
title: "TransformControls"
sidebar_label: "TransformControls"
description: "Controls for transforming objects in 3D space with an interactive gizmo."
---

```swift title="Declaration"
open class TransformControls: EventDispatcher
```

Controls for transforming objects in 3D space with an interactive gizmo.

Transform controls adapt the interaction model of DCC tools such as
Blender. Unlike the camera controls, `TransformControls` is not intended to
transform the scene's camera. The attached object is expected to be part of
the scene graph.

Add `getHelper()` to the scene to display the gizmo. The helper is a scene
object whose matrices are updated while dragging.

Dispatches `change`, `mouseDown`, `mouseUp`, `objectChange`, and
`dragging-changed` events through `EventDispatcher`.

```js
const controls = new TransformControls( camera, renderer.domElement );
controls.addEventListener( 'change', function () {
	renderer.render( scene, camera );
} );
scene.add( controls.getHelper() );
controls.attach( mesh );
```

```swift
let controls = TransformControls(camera, host)
controls.addEventListener("change") { _ in
    renderer.render(scene, camera)
}
scene.add(controls.getHelper())
controls.attach(mesh)
```

## Initializers

### init

```swift title="Declaration"
public init(_ camera: Camera, _ host: (any ControlsHost)? = nil)
```

Creates a transform controls instance for the given camera.

The optional host supplies viewport bounds, pointer capture, and
pointer lock state. Input events are delivered through the explicit
handler methods.

## Properties

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera of the rendered scene.

### object

```swift title="Declaration"
public var object: Object3D?
```

The 3D object currently attached to the controls.

### enabled

```swift title="Declaration"
public var enabled: Bool
```

Whether the controls respond to user input.

### axis

```swift title="Declaration"
public var axis: String?
```

The current transformation axis: `"X"`, `"Y"`, `"Z"`, `"XY"`, `"YZ"`,
`"XZ"`, `"XYZ"`, `"E"`, or `"XYZE"`.

### mode

```swift title="Declaration"
public var mode: String
```

The current transformation mode: `"translate"`, `"rotate"`, or `"scale"`.

### translationSnap

```swift title="Declaration"
public var translationSnap: CGFloat?
```

The translation step in world units, or `nil` for continuous translation.

### rotationSnap

```swift title="Declaration"
public var rotationSnap: CGFloat?
```

The rotation step in radians, or `nil` for continuous rotation.

### scaleSnap

```swift title="Declaration"
public var scaleSnap: CGFloat?
```

The scale step, or `nil` for continuous scaling.

### space

```swift title="Declaration"
public var space: String
```

The coordinate space used for transformations: `"world"` or `"local"`.

### size

```swift title="Declaration"
public var size: CGFloat
```

The size of the gizmo relative to its default size.

### viewport

```swift title="Declaration"
public var viewport: Vector4?
```

The viewport rectangle in logical pixels with a lower-left origin, or
`nil` when the full host bounds are used.

### dragging

```swift title="Declaration"
public var dragging: Bool
```

Whether a drag interaction is currently active.

### showX

```swift title="Declaration"
public var showX: Bool
```

Whether the X-axis helper is visible.

### showY

```swift title="Declaration"
public var showY: Bool
```

Whether the Y-axis helper is visible.

### showZ

```swift title="Declaration"
public var showZ: Bool
```

Whether the Z-axis helper is visible.

### showXY

```swift title="Declaration"
public var showXY: Bool
```

Whether the XY-plane helper is visible.

### showYZ

```swift title="Declaration"
public var showYZ: Bool
```

Whether the YZ-plane helper is visible.

### showXZ

```swift title="Declaration"
public var showXZ: Bool
```

Whether the XZ-plane helper is visible.

### showXYZE

```swift title="Declaration"
public var showXYZE: Bool
```

Whether the XYZE rotation helper is visible.

### showE

```swift title="Declaration"
public var showE: Bool
```

Whether the E rotation helper is visible.

### minX

```swift title="Declaration"
public var minX: CGFloat
```

The minimum allowed X position during translation.

### maxX

```swift title="Declaration"
public var maxX: CGFloat
```

The maximum allowed X position during translation.

### minY

```swift title="Declaration"
public var minY: CGFloat
```

The minimum allowed Y position during translation.

### maxY

```swift title="Declaration"
public var maxY: CGFloat
```

The maximum allowed Y position during translation.

### minZ

```swift title="Declaration"
public var minZ: CGFloat
```

The minimum allowed Z position during translation.

### maxZ

```swift title="Declaration"
public var maxZ: CGFloat
```

The maximum allowed Z position during translation.

### domElement

```swift title="Declaration"
public var domElement: AnyObject?
```

The platform element used for event handling and pointer capture.

## Methods

### getHelper

```swift title="Declaration"
public func getHelper() -> Object3D
```

Returns the visual representation of the controls. Add the helper to
the scene to display and interact with the gizmo.

### connect

```swift title="Declaration"
open func connect(_ element: AnyObject)
```

Connects the controls to the given host element.

### disconnect

```swift title="Declaration"
open func disconnect()
```

Disconnects the controls from their host element.

### dispose

```swift title="Declaration"
open func dispose()
```

Disconnects the controls and releases the helper's geometry and
material resources.

### attach

```swift title="Declaration"
public func attach(_ object: Object3D) -> Self
```

Attaches the given object to the controls and shows the gizmo.

### detach

```swift title="Declaration"
public func detach() -> Self
```

Removes the current object from the controls and hides the gizmo.

### reset

```swift title="Declaration"
public func reset()
```

Restores the attached object's transform to the state captured when the
current drag began.

### getRaycaster

```swift title="Declaration"
public func getRaycaster() -> Raycaster
```

Returns the raycaster used for gizmo interaction.

### getMode

```swift title="Declaration"
public func getMode() -> String
```

Returns the current transformation mode.

### setMode

```swift title="Declaration"
public func setMode(_ mode: String)
```

Sets the transformation mode.

### setTranslationSnap

```swift title="Declaration"
public func setTranslationSnap(_ translationSnap: CGFloat?)
```

Sets the translation snap step, or `nil` to disable snapping.

### setRotationSnap

```swift title="Declaration"
public func setRotationSnap(_ rotationSnap: CGFloat?)
```

Sets the rotation snap step in radians, or `nil` to disable snapping.

### setScaleSnap

```swift title="Declaration"
public func setScaleSnap(_ scaleSnap: CGFloat?)
```

Sets the scale snap step, or `nil` to disable snapping.

### setSize

```swift title="Declaration"
public func setSize(_ size: CGFloat)
```

Sets the size of the gizmo.

### setSpace

```swift title="Declaration"
public func setSpace(_ space: String)
```

Sets the coordinate space used for transformations.

### setColors

```swift title="Declaration"
public func setColors(
    _ xAxis: any MaterialColorConvertible,
    _ yAxis: any MaterialColorConvertible,
    _ zAxis: any MaterialColorConvertible,
    _ active: any MaterialColorConvertible,
)
```

Sets the axis colors and the active highlight color of the gizmo.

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

### pointerHover

```swift title="Declaration"
public func pointerHover(_ pointer: Vector2?)
```

Updates the highlighted axis from the given normalized device pointer.

### pointerDown

```swift title="Declaration"
public func pointerDown(_ pointer: Vector2?, button: Int = 0)
```

Begins a drag when an axis is selected.

### pointerMove

```swift title="Declaration"
public func pointerMove(_ pointer: Vector2?, button: Int = -1)
```

Applies an active drag transform from the given normalized pointer.

### pointerUp

```swift title="Declaration"
public func pointerUp(button: Int = 0)
```

Ends the current drag interaction.

Defined in `Sources/ThreeControls/Transform/TransformControls.swift` and module `ThreeControls`.

