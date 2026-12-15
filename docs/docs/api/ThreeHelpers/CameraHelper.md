---
title: "CameraHelper"
sidebar_label: "CameraHelper"
description: "A helper that visualizes the frustum of a camera using line segments."
---

```swift title="Declaration"
open class CameraHelper: LineSegments
```

A helper that visualizes the frustum of a camera using line segments.

`CameraHelper` must be a child of the scene. When the camera is transformed
or its projection matrix changes, call `update()`.

```js
const camera = new THREE.PerspectiveCamera( 75, window.innerWidth / window.innerHeight, 0.1, 1000 );
const helper = new THREE.CameraHelper( camera );
scene.add( helper );
```

```swift
let camera = PerspectiveCamera(75, 16 / 9, 0.1, 1000)
let helper = CameraHelper(camera)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ camera: Camera)
```

Creates a camera helper for the given camera.

## Properties

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera being visualized.

### pointMap

```swift title="Declaration"
public var pointMap: [String: [Int]]
```

The points used to visualize the camera, keyed by point name.

## Methods

### setColors

```swift title="Declaration"
public func setColors(
    _ frustum: Color,
    _ cone: Color,
    _ up: Color,
    _ target: Color,
    _ cross: Color,
) -> Self
```

Defines the colors of the frustum, cone, up, target, and cross lines.

### update

```swift title="Declaration"
public func update()
```

Updates the helper based on the projection matrix of the camera.

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/CameraHelper.swift` and module `ThreeHelpers`.

