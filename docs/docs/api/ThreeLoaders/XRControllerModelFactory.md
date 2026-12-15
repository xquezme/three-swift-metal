---
title: "XRControllerModelFactory"
sidebar_label: "XRControllerModelFactory"
description: "Loads and manages XR controller models using native loaders."
---

```swift title="Declaration"
public final class XRControllerModelFactory
```

Loads and manages XR controller models using native loaders.

## Initializers

### init

```swift title="Declaration"
public init(gltfLoader: GLTFLoader? = nil, onLoad: ((Object3D) -> Void)? = nil)
```

## Properties

### gltfLoader

```swift title="Declaration"
public var gltfLoader: GLTFLoader?
```

The glTF loader used for default model loading.

### path

```swift title="Declaration"
public var path: String = XRControllerModelDefaultProfilesPath
```

The profile repository path.

### onLoad

```swift title="Declaration"
public var onLoad: ((Object3D) -> Void)?
```

A callback invoked when a controller model asset is loaded.

### profileResolver

```swift title="Declaration"
public var profileResolver: XRControllerProfileResolver?
```

An optional profile resolver override.

### modelLoader

```swift title="Declaration"
public var modelLoader: XRControllerModelLoader?
```

An optional model loader override.

## Methods

### setPath

```swift title="Declaration"
public func setPath(_ path: String) -> XRControllerModelFactory
```

Sets the model repository path.

### createControllerModel

```swift title="Declaration"
public func createControllerModel(controller: WebXRControllerSpace) -> XRControllerModel
```

Creates a controller model that reacts to controller connection events.

Defined in `Sources/ThreeLoaders/XR/XRControllerModelFactory.swift` and module `ThreeLoaders`.

