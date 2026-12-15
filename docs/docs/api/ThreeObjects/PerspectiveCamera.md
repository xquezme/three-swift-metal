---
title: "PerspectiveCamera"
sidebar_label: "PerspectiveCamera"
description: "A camera that uses perspective projection."
---

```swift title="Declaration"
open class PerspectiveCamera: Camera
```

A camera that uses perspective projection.

```js
const camera = new THREE.PerspectiveCamera( 45, width / height, 1, 1000 );
scene.add( camera );
```

```swift
let camera = PerspectiveCamera(45, width / height, 1, 1000)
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
    _ fov: CGFloat,
    _ aspect: CGFloat = 1,
    _ near: CGFloat = 0.1,
    _ far: CGFloat = 2000,
)
```

Creates a perspective camera with the given parameters.

## Properties

### fov

```swift title="Declaration"
public var fov: CGFloat = 50
```

The vertical field of view in degrees.

### zoom

```swift title="Declaration"
public var zoom: CGFloat = 1
```

The zoom factor of the camera.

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

### focus

```swift title="Declaration"
public var focus: CGFloat = 10
```

The object distance used for stereoscopy and depth-of-field effects.

### aspect

```swift title="Declaration"
public var aspect: CGFloat = 1
```

The aspect ratio of the camera.

### view

```swift title="Declaration"
public var view: CameraView?
```

The frustum window specification, or `nil` when no view offset is used.

### filmGauge

```swift title="Declaration"
public var filmGauge: CGFloat = 35
```

The film gauge used for focal length calculations.

### filmOffset

```swift title="Declaration"
public var filmOffset: CGFloat = 0
```

The horizontal off-center film offset.

### isOrthographicCamera

```swift title="Declaration"
public var isOrthographicCamera: Bool
```

Whether this camera is an orthographic camera.

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### setFocalLength

```swift title="Declaration"
public func setFocalLength(_ focalLength: CGFloat)
```

Sets the field of view from a focal length using the current film gauge.

### getFocalLength

```swift title="Declaration"
public func getFocalLength() -> CGFloat
```

Returns the focal length computed from the current field of view and film gauge.

### getEffectiveFOV

```swift title="Declaration"
public func getEffectiveFOV() -> CGFloat
```

Returns the effective vertical field of view in degrees, accounting for zoom.

### getFilmWidth

```swift title="Declaration"
public func getFilmWidth() -> CGFloat
```

Returns the width of the image on the film.

### getFilmHeight

```swift title="Declaration"
public func getFilmHeight() -> CGFloat
```

Returns the height of the image on the film.

### getViewBounds

```swift title="Declaration"
public func getViewBounds(
    _ distance: CGFloat,
    _ minTarget: inout Vector2,
    _ maxTarget: inout Vector2,
)
```

Computes the view rectangle bounds at the given distance.

### getViewSize

```swift title="Declaration"
public func getViewSize(_ distance: CGFloat, _ target: inout Vector2) -> Vector2
```

Computes the viewable rectangle width and height at the given distance.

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

Defined in `Sources/ThreeObjects/Cameras/PerspectiveCamera.swift` and module `ThreeObjects`.

