---
title: "DragControls"
sidebar_label: "DragControls"
description: "Controls that provide drag-and-drop interaction for objects."
---

```swift title="Declaration"
open class DragControls: Controls
```

Controls that provide drag-and-drop interaction for objects.

```js
const controls = new DragControls( objects, camera, renderer.domElement );
controls.addEventListener( 'dragstart', function ( event ) {
	event.object.material.emissive.set( 0xaaaaaa );
} );
```

```swift
let controls = DragControls(objects, camera, host)
controls.addEventListener("dragstart") { event in
    let object = event.value("object", as: Object3D.self)
}
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ objects: [Object3D],
    _ camera: Object3D,
    _ host: (any ControlsHost)? = nil,
)
```

Creates a drag controls instance.

## Properties

### objects

```swift title="Declaration"
public var objects: [Object3D]
```

The draggable 3D objects.

### recursive

```swift title="Declaration"
public var recursive: Bool = true
```

Whether children of draggable objects can be dragged independently.

### transformGroup

```swift title="Declaration"
public var transformGroup: Bool = false
```

Whether the entire group is transformed instead of individual objects.

### rotateSpeed

```swift title="Declaration"
public var rotateSpeed: CGFloat = 1
```

The speed at which objects rotate in rotate mode.

### raycaster

```swift title="Declaration"
public var raycaster: Raycaster = Raycaster()
```

The raycaster used to find draggable objects.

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

Handles a pointer-cancel or pointer-leave event.

### handlePointerCancel (2)

```swift title="Declaration"
public func handlePointerCancel(_ event: ControlsPointerEvent)
```

Handles a pointer-cancel event.

### handlePointerLeave

```swift title="Declaration"
public func handlePointerLeave()
```

Handles a pointer-leave event.

### handleContextMenu

```swift title="Declaration"
public func handleContextMenu()
```

Handles a context-menu event.

Defined in `Sources/ThreeControls/Transform/DragControls.swift` and module `ThreeControls`.

