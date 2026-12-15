---
title: "XRHandModelFactory"
sidebar_label: "XRHandModelFactory"
description: "Factory for WebXR hand models."
---

```swift title="Declaration"
public final class XRHandModelFactory
```

Factory for WebXR hand models.

## Initializers

### init

```swift title="Declaration"
public init(
    gltfLoader: GLTFLoader? = nil,
    onLoad: ((Object3D) -> Void)? = nil,
)
```

Creates a hand model factory.

## Properties

### gltfLoader

```swift title="Declaration"
public let gltfLoader: GLTFLoader?
```

The glTF loader used for mesh profiles.

### path

```swift title="Declaration"
public var path: String?
```

The model repository path.

### onLoad

```swift title="Declaration"
public let onLoad: ((Object3D) -> Void)?
```

The callback invoked when an asset finishes loading.

### onLoadGLTF

```swift title="Declaration"
public let onLoadGLTF: ((GLTF) -> Void)?
```

The callback invoked when an asset finishes loading with glTF data.

## Methods

### setPath

```swift title="Declaration"
public func setPath(_ path: String) -> Self
```

Sets the hand model repository path.

### createHandModel

```swift title="Declaration"
public func createHandModel(controller: WebXRControllerSpace, profile: String = "spheres") -> XRHandModel
```

Creates a hand model for a controller and profile (`spheres`, `boxes`, or `mesh`).

Defined in `Sources/ThreeLoaders/XR/XRHandModels.swift` and module `ThreeLoaders`.

