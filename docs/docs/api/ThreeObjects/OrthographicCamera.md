---
title: "OrthographicCamera"
sidebar_label: "OrthographicCamera"
description: "A camera that uses orthographic projection."
---

```swift title="Declaration"
open class OrthographicCamera: Camera
```

A camera that uses orthographic projection.

```js
const camera = new THREE.OrthographicCamera( width / - 2, width / 2, height / 2, height / - 2, 1, 1000 );
scene.add( camera );
```

```swift
let camera = OrthographicCamera(width / -2, width / 2, height / 2, height / -2, 1, 1000)
scene.add(camera)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ left: CGFloat = -1,
    _ right: CGFloat = 1,
    _ top: CGFloat = 1,
    _ bottom: CGFloat = -1,
    _ near: CGFloat = 0.1,
    _ far: CGFloat = 2000,
)
```

Creates an orthographic camera with the given frustum planes.

## Properties

### zoom

```swift title="Declaration"
public var zoom: CGFloat = 1
```

The zoom factor of the camera.

### view

```swift title="Declaration"
public var view: CameraView?
```

The frustum window specification, or `nil` when no view offset is used.

### left

```swift title="Declaration"
public var left: CGFloat = -1
```

The left plane of the camera's frustum.

### right

```swift title="Declaration"
public var right: CGFloat = 1
```

The right plane of the camera's frustum.

### top

```swift title="Declaration"
public var top: CGFloat = 1
```

The top plane of the camera's frustum.

### bottom

```swift title="Declaration"
public var bottom: CGFloat = -1
```

The bottom plane of the camera's frustum.

### near

```swift title="Declaration"
public var near: CGFloat = 0.1
```

The camera's near plane.

### far

```swift title="Declaration"
public var far: CGFloat = 2000
```

The camera's far plane.

### isPerspectiveCamera

```swift title="Declaration"
public var isPerspectiveCamera: Bool
```

Whether this camera is a perspective camera.

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### setViewOffset

```swift title="Declaration"
public func setViewOffset(
    _ fullWidth: CGFloat,
    _ fullHeight: CGFloat,
    _ x: CGFloat,
    _ y: CGFloat,
    _ width: CGFloat,
    _ height: CGFloat,
)
```

Sets an offset in a larger frustum for multi-monitor setups.

### clearViewOffset

```swift title="Declaration"
public func clearViewOffset()
```

Removes the view offset from the projection matrix.

### updateProjectionMatrix

```swift title="Declaration"
public func updateProjectionMatrix()
```

Updates the camera's projection matrix from its properties.

### toJSON

```swift title="Declaration"
open override func toJSON() -> [String: Any]
```

### toJSON (2)

```swift title="Declaration"
open override func toJSON(_ meta: inout [String: Any]) -> [String: Any]
```

Defined in `Sources/ThreeObjects/Cameras/OrthographicCamera.swift` and module `ThreeObjects`.

