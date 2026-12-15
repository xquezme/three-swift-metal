---
title: "TSWSkeletonUtils"
sidebar_label: "TSWSkeletonUtils"
description: "Public class TSWSkeletonUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSkeletonUtils: NSObject
```

## Methods

### retarget

```swift title="Declaration"
public static func retarget(
    _ target: TSWSkeleton,
    sourceSkeleton source: TSWSkeleton,
    options: TSWSkeletonRetargetOptions?,
)
```

### retarget (2)

```swift title="Declaration"
public static func retarget(
    _ target: TSWObject3D,
    sourceObject source: TSWObject3D,
    options: TSWSkeletonRetargetOptions?,
)
```

### retarget (3)

```swift title="Declaration"
public static func retarget(
    _ target: TSWSkeleton,
    sourceObject source: TSWObject3D,
    options: TSWSkeletonRetargetOptions?,
)
```

### retarget (4)

```swift title="Declaration"
public static func retarget(
    _ target: TSWObject3D,
    sourceSkeleton source: TSWSkeleton,
    options: TSWSkeletonRetargetOptions?,
)
```

### retargetClip

```swift title="Declaration"
public static func retargetClip(
    _ target: TSWObject3D,
    sourceObject source: TSWObject3D,
    clip: TSWAnimationClip,
    options: TSWSkeletonRetargetOptions?,
) -> TSWAnimationClip
```

### retargetClip (2)

```swift title="Declaration"
public static func retargetClip(
    _ target: TSWObject3D,
    sourceSkeleton source: TSWSkeleton,
    clip: TSWAnimationClip,
    options: TSWSkeletonRetargetOptions?,
) -> TSWAnimationClip
```

### clone

```swift title="Declaration"
public static func clone(_ source: TSWObject3D) -> TSWObject3D
```

Defined in `Sources/ThreeObjC/Helpers/TSWSkeletonUtils.swift` and module `ThreeObjC`.

