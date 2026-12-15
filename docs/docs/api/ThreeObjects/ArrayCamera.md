---
title: "ArrayCamera"
sidebar_label: "ArrayCamera"
description: "A camera that renders a scene with a predefined array of sub-cameras."
---

```swift title="Declaration"
open class ArrayCamera: PerspectiveCamera
```

A camera that renders a scene with a predefined array of sub-cameras.

```js
const camera = new THREE.ArrayCamera( [ leftCamera, rightCamera ] );
scene.add( camera );
```

```swift
let camera = ArrayCamera([leftCamera, rightCamera])
scene.add(camera)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ array: [PerspectiveCamera])
```

Creates an array camera from the given sub-cameras.

## Properties

### isMultiViewCamera

```swift title="Declaration"
public var isMultiViewCamera: Bool = false
```

Whether this camera is used with multiview rendering.

### cameras

```swift title="Declaration"
public var cameras: [PerspectiveCamera] = []
```

The perspective sub-cameras.

### subCameras

```swift title="Declaration"
public var subCameras: [PerspectiveCamera]
```

An alias for the perspective sub-cameras.

### perCameraFrustumCulled

```swift title="Declaration"
public var perCameraFrustumCulled: Bool = false
```

Whether objects are frustum culled per sub-camera.

### cameraSources

```swift title="Declaration"
public var cameraSources: [any CameraMatrixSource]
```

Defined in `Sources/ThreeObjects/Cameras/ArrayCamera.swift` and module `ThreeObjects`.

