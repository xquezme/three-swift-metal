---
title: "CCDIKSolver"
sidebar_label: "CCDIKSolver"
description: "Solves inverse kinematics with the cyclic coordinate descent algorithm."
---

```swift title="Declaration"
public final class CCDIKSolver
```

Solves inverse kinematics with the cyclic coordinate descent algorithm.

`CCDIKSolver` is designed to work with instances of `SkinnedMesh`.

```js
const solver = new CCDIKSolver( mesh, iks );
solver.update();
```

```swift
let solver = CCDIKSolver(mesh, iks)
solver.update()
```

## Nested Types

### IK

```swift title="Declaration"
public struct IK: Sendable, Equatable
```

The target and effector configuration for an IK chain.

#### Properties

##### target

```swift title="Declaration"
public var target: Int
```

The target bone index in the skeleton bone array.

##### effector

```swift title="Declaration"
public var effector: Int
```

The effector bone index in the skeleton bone array.

##### links

```swift title="Declaration"
public var links: [BoneLink]
```

The links in the chain.

##### iteration

```swift title="Declaration"
public var iteration: Int
```

The number of solver iterations.

##### minAngle

```swift title="Declaration"
public var minAngle: CGFloat?
```

The minimum rotation angle in a step, in radians.

##### maxAngle

```swift title="Declaration"
public var maxAngle: CGFloat?
```

The maximum rotation angle in a step, in radians.

##### blendFactor

```swift title="Declaration"
public var blendFactor: CGFloat?
```

The blend factor applied to this chain.

### BoneLink

```swift title="Declaration"
public struct BoneLink: Sendable, Equatable
```

A link in an IK chain.

#### Properties

##### index

```swift title="Declaration"
public var index: Int
```

The bone index in the skeleton bone array.

##### limitation

```swift title="Declaration"
public var limitation: Vector3?
```

The rotation axis limitation.

##### rotationMin

```swift title="Declaration"
public var rotationMin: Vector3?
```

The minimum rotation limit in radians.

##### rotationMax

```swift title="Declaration"
public var rotationMax: Vector3?
```

The maximum rotation limit in radians.

##### enabled

```swift title="Declaration"
public var enabled: Bool
```

Whether the link participates in solving.

## Initializers

### init

```swift title="Declaration"
public init(_ mesh: SkinnedMesh, _ iks: [IK] = [])
```

Creates a solver for the given skinned mesh and IK chains.

## Properties

### mesh

```swift title="Declaration"
public var mesh: SkinnedMesh
```

The skinned mesh.

### iks

```swift title="Declaration"
public var iks: [IK]
```

The IK objects.

## Methods

### update

```swift title="Declaration"
public func update(globalBlendFactor: CGFloat = 1.0) -> CCDIKSolver
```

Updates all IK chains.

### updateOne

```swift title="Declaration"
public func updateOne(_ ik: IK, overrideBlend: CGFloat = 1.0) -> CCDIKSolver
```

Updates one IK chain.

### createHelper

```swift title="Declaration"
public func createHelper(_ sphereSize: CGFloat) -> CCDIKHelper
```

Creates a helper for visualizing the IK chains.

Defined in `Sources/ThreeAnimation/IK/CCDIKSolver.swift` and module `ThreeAnimation`.

