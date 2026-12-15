---
title: "CCDIKHelper"
sidebar_label: "CCDIKHelper"
description: "Helper for visualizing IK bones."
---

```swift title="Declaration"
public final class CCDIKHelper: Object3D
```

Helper for visualizing IK bones.

```js
const helper = solver.createHelper( 0.25 );
scene.add( helper );
```

```swift
let helper = solver.createHelper(0.25)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ mesh: SkinnedMesh,
    _ iks: [CCDIKSolver.IK] = [],
    _ sphereSize: CGFloat = 0.25,
)
```

Creates an IK helper for the given mesh and chains.

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### root

```swift title="Declaration"
public var root: SkinnedMesh
```

The skinned mesh this helper refers to.

### iks

```swift title="Declaration"
public var iks: [CCDIKSolver.IK]
```

The IK objects.

### sphereGeometry

```swift title="Declaration"
public var sphereGeometry: SphereGeometry
```

The sphere geometry shared by the helper meshes.

### targetSphereMaterial

```swift title="Declaration"
public var targetSphereMaterial: MeshBasicMaterial
```

The material for target spheres.

### effectorSphereMaterial

```swift title="Declaration"
public var effectorSphereMaterial: MeshBasicMaterial
```

The material for effector spheres.

### linkSphereMaterial

```swift title="Declaration"
public var linkSphereMaterial: MeshBasicMaterial
```

The material for link spheres.

### lineMaterial

```swift title="Declaration"
public var lineMaterial: LineBasicMaterial
```

The material for chain lines.

## Methods

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeAnimation/IK/CCDIKSolver.swift` and module `ThreeAnimation`.

