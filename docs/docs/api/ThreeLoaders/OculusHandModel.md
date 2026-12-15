---
title: "OculusHandModel"
sidebar_label: "OculusHandModel"
description: "An Oculus-style hand model attached to a WebXR hand controller."
---

```swift title="Declaration"
public final class OculusHandModel: Object3D
```

An Oculus-style hand model attached to a WebXR hand controller.

```js
const handModel = new OculusHandModel( controller );
controller.add( handModel );
```

```swift
let handModel = OculusHandModel(controller: controller)
controller.add(handModel)
```

## Initializers

### init

```swift title="Declaration"
public init(
    controller: WebXRControllerSpace,
    loader: GLTFLoader? = nil,
    onLoad: ((Object3D) -> Void)? = nil,
    meshModel: XRHandMeshModel? = nil,
)
```

Creates an Oculus hand model.

- Parameters:
  - controller: The hand controller.
  - loader: An optional glTF loader.
  - onLoad: A callback invoked with the loaded hand mesh.
  - meshModel: An optional preconfigured mesh controller, used by tests or custom loaders.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty hand model.

## Properties

### touchRadius

```swift title="Declaration"
public static let touchRadius: CGFloat = 0.01
```

The touch radius around the index finger tip.

### pointingJoint

```swift title="Declaration"
public static let pointingJoint = "index-finger-tip"
```

The joint name used for pointing.

### controller

```swift title="Declaration"
public let controller: WebXRControllerSpace
```

The hand controller.

### motionController

```swift title="Declaration"
public var motionController: XRHandMeshModel?
```

The skinned hand motion controller.

### envMap

```swift title="Declaration"
public var envMap: Texture?
```

The optional environment map.

### loader

```swift title="Declaration"
public let loader: GLTFLoader?
```

The glTF loader used for the hand mesh.

### onLoad

```swift title="Declaration"
public let onLoad: ((Object3D) -> Void)?
```

A callback executed when the hand mesh loads.

### path

```swift title="Declaration"
public var path: String?
```

The model repository path.

### mesh

```swift title="Declaration"
public var mesh: Object3D?
```

The model mesh root.

### xrInputSource

```swift title="Declaration"
public var xrInputSource: WebXRInputSource?
```

The input source that created the hand model.

## Methods

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

Updates the world matrix and the skinned hand mesh.

### getPointerPosition

```swift title="Declaration"
public func getPointerPosition() -> Vector3?
```

Returns the index finger tip position, or `nil` when it is not tracked.

### intersectBoxObject

```swift title="Declaration"
public func intersectBoxObject(_ boxObject: Object3D) -> Bool
```

Returns whether the pointer sphere intersects the given object's box.

### checkButton

```swift title="Declaration"
public func checkButton(
    _ boxObject: Object3D,
    onPress: () -> Void,
    onClear: () -> Void,
    isPressed: () -> Bool,
    whilePressed: () -> Void,
)
```

Runs press, release, and hold callbacks based on pointer intersection.

Defined in `Sources/ThreeLoaders/XR/OculusHandModel.swift` and module `ThreeLoaders`.

