---
title: "StereoCamera"
sidebar_label: "StereoCamera"
description: "A camera that renders with two perspective cameras for stereoscopic output."
---

```swift title="Declaration"
open class StereoCamera
```

A camera that renders with two perspective cameras for stereoscopic output.

```js
const stereoCamera = new THREE.StereoCamera();
stereoCamera.aspect = 0.5;
stereoCamera.update( camera );
```

```swift
let stereoCamera = StereoCamera()
stereoCamera.aspect = 0.5
stereoCamera.update(camera)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### type

```swift title="Declaration"
public var type: String = "StereoCamera"
```

The type used for serialization and type detection.

### aspect

```swift title="Declaration"
public var aspect: CGFloat = 1
```

The aspect multiplier applied to the source camera's aspect ratio.

### eyeSep

```swift title="Declaration"
public var eyeSep: CGFloat = 0.064
```

The distance between the left and right eye cameras.

### cameraL

```swift title="Declaration"
public let cameraL: PerspectiveCamera
```

The camera representing the left eye.

### cameraR

```swift title="Declaration"
public let cameraR: PerspectiveCamera
```

The camera representing the right eye.

## Methods

### update

```swift title="Declaration"
public func update(_ camera: PerspectiveCamera)
```

Updates the stereo cameras from the given perspective camera.

Defined in `Sources/ThreeObjects/Cameras/StereoCamera.swift` and module `ThreeObjects`.

