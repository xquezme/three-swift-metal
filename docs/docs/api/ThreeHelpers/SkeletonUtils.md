---
title: "SkeletonUtils"
sidebar_label: "SkeletonUtils"
description: "Utilities for cloning and retargeting skinned meshes and skeletons."
---

```swift title="Declaration"
public enum SkeletonUtils
```

Utilities for cloning and retargeting skinned meshes and skeletons.

```js
import * as SkeletonUtils from 'three/addons/utils/SkeletonUtils.js';
const clone = SkeletonUtils.clone( skinnedMesh );
```

```swift
let clone = SkeletonUtils.clone(skinnedMesh)
```

## Nested Types

### RetargetOptions

```swift title="Declaration"
public struct RetargetOptions
```

Options for skeleton retargeting.

#### Properties

##### useFirstFramePosition

```swift title="Declaration"
public var useFirstFramePosition: Bool
```

Whether to use the first frame position for the hip bone.

##### fps

```swift title="Declaration"
public var fps: CGFloat?
```

The clip sampling rate.

##### names

```swift title="Declaration"
public var names: [String: String]
```

The mapping from target bone names to source bone names.

##### getBoneName

```swift title="Declaration"
public var getBoneName: ((Bone) -> String)?
```

A custom mapping from target bone to source bone name.

##### trim

```swift title="Declaration"
public var trim: [CGFloat]?
```

An optional start and end trim time in seconds.

##### preserveBoneMatrix

```swift title="Declaration"
public var preserveBoneMatrix: Bool
```

Whether to preserve target bone matrices.

##### preserveBonePositions

```swift title="Declaration"
public var preserveBonePositions: Bool
```

Whether to preserve target bone positions.

##### useTargetMatrix

```swift title="Declaration"
public var useTargetMatrix: Bool
```

Whether to use the target matrix directly.

##### hip

```swift title="Declaration"
public var hip: String
```

The name of the source hip bone.

##### hipInfluence

```swift title="Declaration"
public var hipInfluence: Vector3
```

##### scale

```swift title="Declaration"
public var scale: CGFloat
```

The global retarget scale.

##### localOffsets

```swift title="Declaration"
public var localOffsets: [String: Matrix4]
```

Local offsets applied to named target bones.

##### hipPosition

```swift title="Declaration"
public var hipPosition: Vector3?
```

An additional hip position offset.

## Methods

### retarget

```swift title="Declaration"
public static func retarget(
    _ target: Object3D,
    _ source: Object3D,
    options: RetargetOptions = RetargetOptions(),
)
```

Retargets the skeleton from the source object to the target object.

### retarget (2)

```swift title="Declaration"
public static func retarget(
    _ target: Object3D,
    _ source: Skeleton,
    options: RetargetOptions = RetargetOptions(),
)
```

Retargets a skeleton from a source skeleton.

### retarget (3)

```swift title="Declaration"
public static func retarget(
    _ target: Skeleton,
    _ source: Object3D,
    options: RetargetOptions = RetargetOptions(),
)
```

Retargets a skeleton from a source object.

### retarget (4)

```swift title="Declaration"
public static func retarget(
    _ target: Skeleton,
    _ source: Skeleton,
    options: RetargetOptions = RetargetOptions(),
)
```

Retargets one skeleton to another.

### retargetClip

```swift title="Declaration"
public static func retargetClip(
    _ target: Object3D,
    _ source: Object3D,
    _ clip: AnimationClip,
    options: RetargetOptions = RetargetOptions(),
) -> AnimationClip
```

Retargets an animation clip from a source object to a target object.

### retargetClip (2)

```swift title="Declaration"
public static func retargetClip(
    _ target: Object3D,
    _ source: Skeleton,
    _ clip: AnimationClip,
    options: RetargetOptions = RetargetOptions(),
) -> AnimationClip
```

Retargets an animation clip from a source skeleton to a target object.

### clone

```swift title="Declaration"
public static func clone(_ source: Object3D) -> Object3D
```

Clones a 3D object and rebinds cloned skinned meshes to cloned bones.

Defined in `Sources/ThreeHelpers/Utilities/SkeletonUtils.swift` and module `ThreeHelpers`.

