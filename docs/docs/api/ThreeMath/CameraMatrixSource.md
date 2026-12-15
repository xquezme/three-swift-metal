---
title: "CameraMatrixSource"
sidebar_label: "CameraMatrixSource"
description: "The camera matrices needed by Vector3.project(_:) and Vector3.unproject(_:)."
---

```swift title="Declaration"
public protocol CameraMatrixSource
```

The camera matrices needed by `Vector3.project(_:)` and `Vector3.unproject(_:)`.

Cameras in ThreeObjects conform to this protocol; the math module stays independent of the scene graph.

```js
const v = new THREE.Vector3( 2, 3, 4 );
v.project( camera );
```

```swift
var v = Vector3(2, 3, 4)
v.project(camera)
```

## Properties

### matrixWorldInverse

```swift title="Declaration"
var matrixWorldInverse: Matrix4
```

### projectionMatrix

```swift title="Declaration"
var projectionMatrix: Matrix4
```

### projectionMatrixInverse

```swift title="Declaration"
var projectionMatrixInverse: Matrix4
```

### matrixWorld

```swift title="Declaration"
var matrixWorld: Matrix4
```

### coordinateSystem

```swift title="Declaration"
var coordinateSystem: CoordinateSystem
```

### reversedDepth

```swift title="Declaration"
var reversedDepth: Bool
```

### coordinateSystem (2)

```swift title="Declaration"
public var coordinateSystem: CoordinateSystem
```

### reversedDepth (2)

```swift title="Declaration"
public var reversedDepth: Bool
```

Defined in `Sources/ThreeMath/Camera/CameraMatrixSource.swift` and module `ThreeMath`.

