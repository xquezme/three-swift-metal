---
title: "CubeCamera"
sidebar_label: "CubeCamera"
description: "A camera that captures its surroundings into a cube render target."
---

```swift title="Declaration"
open class CubeCamera: Object3D
```

A camera that captures its surroundings into a cube render target.

The renderer is supplied through the `onRender` closure hook: each face of
the cube invokes it with the corresponding face camera and cube face index.

```js
const cubeCamera = new THREE.CubeCamera( 1, 100000, cubeRenderTarget );
scene.add( cubeCamera );
cubeCamera.update( renderer, scene );
```

```swift
let cubeCamera = CubeCamera(1, 100000, cubeRenderTarget)
scene.add(cubeCamera)
cubeCamera.onRender = { camera, scene, faceCamera, face in
    renderScene(scene, faceCamera, face)
}
cubeCamera.update(scene)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ near: CGFloat, _ far: CGFloat, _ renderTarget: RenderTarget? = nil)
```

Creates a cube camera with the given near/far planes and render target.

## Properties

### renderTarget

```swift title="Declaration"
public var renderTarget: RenderTarget?
```

The cube render target, or `nil` when none is attached.

### coordinateSystem

```swift title="Declaration"
public var coordinateSystem: CoordinateSystem?
```

The coordinate system used to orient the face cameras.

### activeMipmapLevel

```swift title="Declaration"
public var activeMipmapLevel: Int = 0
```

The active mipmap level.

### onRender

```swift title="Declaration"
public var onRender: (@MainActor (CubeCamera, Scene, PerspectiveCamera, Int) -> Void)?
```

A closure invoked for each cube face when `update(_:)` runs.

## Methods

### updateCoordinateSystem

```swift title="Declaration"
public func updateCoordinateSystem()
```

Reorients the face cameras for the current coordinate system.

### update

```swift title="Declaration"
public func update(_ scene: Scene)
```

Updates the cube camera by invoking the render hook for each face.

### update (2)

```swift title="Declaration"
public func update(
    _ scene: Scene,
    _ render: @escaping @MainActor (Scene, PerspectiveCamera, Int) -> Void,
)
```

Updates the cube camera with an explicit per-face render closure.

Defined in `Sources/ThreeObjects/Cameras/CubeCamera.swift` and module `ThreeObjects`.

