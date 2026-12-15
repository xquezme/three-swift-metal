---
title: "XRHandModel"
sidebar_label: "XRHandModel"
description: "A hand model container added to a WebXR hand controller."
---

```swift title="Declaration"
open class XRHandModel: Object3D
```

A hand model container added to a WebXR hand controller.

## Initializers

### init

```swift title="Declaration"
public init(controller: WebXRControllerSpace)
```

Creates a hand model attached to a controller.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty hand model.

## Properties

### controller

```swift title="Declaration"
public let controller: WebXRControllerSpace
```

The hand controller.

### envMap

```swift title="Declaration"
public var envMap: Texture?
```

The environment map assigned to the hand model.

### mesh

```swift title="Declaration"
public var mesh: Object3D?
```

The primary mesh or root object of the hand model.

### updateHandler

```swift title="Declaration"
public var updateHandler: (() -> Void)?
```

The motion controller update closure.

## Methods

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

Updates the world matrix and then refreshes the tracked hand mesh.

Defined in `Sources/ThreeLoaders/XR/XRHandModels.swift` and module `ThreeLoaders`.

