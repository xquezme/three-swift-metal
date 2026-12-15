---
title: "Sculptor"
sidebar_label: "Sculptor"
description: "A brush-based mesh sculptor with programmatic ray and pointer strokes."
---

```swift title="Declaration"
public final class Sculptor: EventDispatcher
```

A brush-based mesh sculptor with programmatic ray and pointer strokes.

```js
const sculptor = new Sculptor( mesh, camera );
sculptor.connect( canvas );
```

```swift
let sculptor = Sculptor(mesh: mesh, camera: camera)
sculptor.setViewportRect(viewport)
```

## Initializers

### init

```swift title="Declaration"
public init(mesh: Mesh, camera: Camera)
```

Creates a sculptor for a mesh and camera.

## Properties

### mesh

```swift title="Declaration"
public let mesh: Mesh
```

The mesh being sculpted.

### camera

```swift title="Declaration"
public let camera: Camera
```

The camera used for pointer picking.

### domElement

```swift title="Declaration"
public var domElement: AnyObject?
```

The native view or object connected for pointer input.

### enabled

```swift title="Declaration"
public var enabled = true
```

Whether pointer input is enabled.

## Methods

### connect

```swift title="Declaration"
public func connect(_ element: AnyObject)
```

Connects a platform view and captures its bounds for pointer input.

### setViewportRect

```swift title="Declaration"
public func setViewportRect(_ rect: CGRect)
```

Sets the viewport rectangle used for pointer coordinates.

### disconnect

```swift title="Declaration"
public func disconnect()
```

Disconnects pointer input and ends any active stroke.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the sculptor without disposing the mesh.

### beginStroke

```swift title="Declaration"
public func beginStroke() -> Sculptor
```

Begins a stroke and dispatches `start`.

### endStroke

```swift title="Declaration"
public func endStroke() -> Sculptor
```

Ends a stroke, updates exact bounds, and dispatches `end`.

### strokeFromRay

```swift title="Declaration"
public func strokeFromRay(_ ray: Ray, worldRadius: CGFloat) -> Bool
```

Applies a ray stamp and starts a stroke on a hit.

### pickFromRay

```swift title="Declaration"
public func pickFromRay(_ ray: Ray, worldRadius: CGFloat) -> Bool
```

Updates the current hit from a world-space ray without sculpting.

### pickFromPointer

```swift title="Declaration"
public func pickFromPointer(_ clientX: CGFloat, _ clientY: CGFloat) -> Bool
```

Updates the current hit from client coordinates without sculpting.

### pointerDown

```swift title="Declaration"
public func pointerDown(_ x: CGFloat, _ y: CGFloat, button: Int = 0, pointerId: Int = 0)
```

Applies a pointer down event for native pointer coordinates.

### pointerMove

```swift title="Declaration"
public func pointerMove(_ x: CGFloat, _ y: CGFloat, pointerId: Int = 0)
```

Applies a pointer move event for native pointer coordinates.

### pointerUp

```swift title="Declaration"
public func pointerUp(_ x: CGFloat = 0, _ y: CGFloat = 0, pointerId: Int = 0)
```

Applies a pointer up event for native pointer coordinates.

### getTool

```swift title="Declaration"
public func getTool() -> String
```

Returns the active tool name.

### setTool

```swift title="Declaration"
public func setTool(_ value: String) -> Sculptor
```

Selects a tool and restores its saved settings.

### getSize

```swift title="Declaration"
public func getSize() -> CGFloat
```

### setSize

```swift title="Declaration"
public func setSize(_ value: CGFloat) -> Sculptor
```

### getStrength

```swift title="Declaration"
public func getStrength() -> CGFloat
```

### setStrength

```swift title="Declaration"
public func setStrength(_ value: CGFloat) -> Sculptor
```

### getNegative

```swift title="Declaration"
public func getNegative() -> Bool
```

### setNegative

```swift title="Declaration"
public func setNegative(_ value: Bool) -> Sculptor
```

### getDetail

```swift title="Declaration"
public func getDetail() -> CGFloat
```

### setDetail

```swift title="Declaration"
public func setDetail(_ value: CGFloat) -> Sculptor
```

### isSculpting

```swift title="Declaration"
public func isSculpting() -> Bool
```

### hasHit

```swift title="Declaration"
public func hasHit() -> Bool
```

### getHitPoint

```swift title="Declaration"
public func getHitPoint(_ target: inout Vector3) -> Vector3
```

### getHitNormal

```swift title="Declaration"
public func getHitNormal(_ target: inout Vector3) -> Vector3
```

### getWorldRadius

```swift title="Declaration"
public func getWorldRadius() -> CGFloat
```

### getGeometry

```swift title="Declaration"
public func getGeometry() -> BufferGeometry
```

Returns a geometry copy containing the active sculpted mesh data.

Defined in `Sources/ThreeHelpers/Generators/Sculptor.swift` and module `ThreeHelpers`.

