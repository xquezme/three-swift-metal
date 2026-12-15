---
title: "XRHandPrimitiveModel"
sidebar_label: "XRHandPrimitiveModel"
description: "One of the primitive hand representations produced by XRHandModelFactory."
---

```swift title="Declaration"
public final class XRHandPrimitiveModel
```

One of the primitive hand representations produced by `XRHandModelFactory`.

## Initializers

### init

```swift title="Declaration"
public init(
    handModel: Object3D,
    controller: WebXRControllerSpace,
    path: String? = nil,
    handedness: String = "none",
    options: [String: String] = [:],
)
```

Creates a primitive hand model.

- Parameters:
  - handModel: The parent hand model.
  - controller: The hand controller containing joint spaces.
  - path: The model path.
  - handedness: The hand handedness.
  - options: Primitive options. `primitive` is `"sphere"` or `"box"`.

## Properties

### controller

```swift title="Declaration"
public let controller: WebXRControllerSpace
```

The hand controller.

### handModel

```swift title="Declaration"
public let handModel: Object3D
```

The hand model receiving the instanced mesh.

### envMap

```swift title="Declaration"
public var envMap: Texture?
```

The optional environment map.

### handMesh

```swift title="Declaration"
public let handMesh: InstancedMesh
```

The instanced mesh with one instance per tracked joint.

### joints

```swift title="Declaration"
public let joints: [String] = [
    "wrist",
    "thumb-metacarpal",
    "thumb-phalanx-proximal",
    "thumb-phalanx-distal",
    "thumb-tip",
    "index-finger-metacarpal",
    "index-finger-phalanx-proximal",
    "index-finger-phalanx-intermediate",
    "index-finger-phalanx-distal",
    "index-finger-tip",
    "middle-finger-metacarpal",
    "middle-finger-phalanx-proximal",
    "middle-finger-phalanx-intermediate",
    "middle-finger-phalanx-distal",
    "middle-finger-tip",
    "ring-finger-metacarpal",
    "ring-finger-phalanx-proximal",
    "ring-finger-phalanx-intermediate",
    "ring-finger-phalanx-distal",
    "ring-finger-tip",
    "pinky-finger-metacarpal",
    "pinky-finger-phalanx-proximal",
    "pinky-finger-phalanx-intermediate",
    "pinky-finger-phalanx-distal",
    "pinky-finger-tip",
]
```

The joint names in hand index order.

## Methods

### updateMesh

```swift title="Declaration"
public func updateMesh()
```

Updates instance matrices from the tracked XR joints.

Defined in `Sources/ThreeLoaders/XR/XRHandModels.swift` and module `ThreeLoaders`.

