---
title: "XRHandMeshModel"
sidebar_label: "XRHandMeshModel"
description: "Hand model backed by a skinned glTF hand asset."
---

```swift title="Declaration"
public final class XRHandMeshModel
```

Hand model backed by a skinned glTF hand asset.

## Initializers

### init

```swift title="Declaration"
public init(
    handModel: Object3D,
    controller: WebXRControllerSpace,
    path: String? = nil,
    handedness: String = "none",
    loader: GLTFLoader? = nil,
    onLoad: ((Object3D) -> Void)? = nil,
    customCache: [String: GLTF]? = nil,
)
```

Creates a mesh hand model and starts loading the glTF hand asset.

### init (2)

```swift title="Declaration"
public init(handModel: Object3D, controller: WebXRControllerSpace, bones: [Bone])
```

Creates a mesh hand model using existing skeleton bones.

## Properties

### defaultProfilePath

```swift title="Declaration"
public static let defaultProfilePath =
    "https://cdn.jsdelivr.net/npm/@webxr-input-profiles/assets@1.0/dist/profiles/generic-hand/"
```

The default generic hand profile path.

### controller

```swift title="Declaration"
public let controller: WebXRControllerSpace
```

The hand controller.

### handModel

```swift title="Declaration"
public let handModel: Object3D
```

The parent hand model.

### bones

```swift title="Declaration"
public var bones: [Bone] = []
```

Bones of the loaded hand skeleton.

## Methods

### updateMesh

```swift title="Declaration"
public func updateMesh()
```

Updates skeleton bone transforms from the tracked XR joints.

Defined in `Sources/ThreeLoaders/XR/XRHandModels.swift` and module `ThreeLoaders`.

