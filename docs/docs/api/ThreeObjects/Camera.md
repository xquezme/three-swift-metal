---
title: "Camera"
sidebar_label: "Camera"
description: "Abstract base class for cameras."
---

```swift title="Declaration"
open class Camera: Object3D
```

Abstract base class for cameras.

Cameras inherit the scene graph behavior of `Object3D` and add view and
projection matrices. Use `PerspectiveCamera` or `OrthographicCamera` for
concrete projections.

```js
const camera = new THREE.Camera();
camera.position.set( 0, 0, 10 );
```

```swift
let camera = Camera()
camera.position.set(0, 0, 10)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### matrixWorldInverse

```swift title="Declaration"
public var matrixWorldInverse: Matrix4 = Matrix4()
```

The inverse of the camera's world matrix.

### projectionMatrix

```swift title="Declaration"
public var projectionMatrix: Matrix4 = Matrix4()
```

The camera's projection matrix.

### projectionMatrixInverse

```swift title="Declaration"
public var projectionMatrixInverse: Matrix4 = Matrix4()
```

The inverse of the camera's projection matrix.

### coordinateSystem

```swift title="Declaration"
public var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem
```

The coordinate system in which the camera is used.

### reversedDepth

```swift title="Declaration"
public var reversedDepth: Bool = false
```

Whether the camera uses a reversed depth buffer.

### usesInvertedLookAt

```swift title="Declaration"
open override var usesInvertedLookAt: Bool
```

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: Object3D, recursive: Bool = true) -> Self
```

### getWorldDirection

```swift title="Declaration"
open override func getWorldDirection(_ target: inout Vector3) -> Vector3
```

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### updateWorldMatrix

```swift title="Declaration"
open override func updateWorldMatrix(
    _ updateParents: Bool = false,
    _ updateChildren: Bool = false,
    force: Bool = false,
)
```

Defined in `Sources/ThreeObjects/Cameras/Camera.swift` and module `ThreeObjects`.

