---
title: "TSWAnimationClipCreator"
sidebar_label: "TSWAnimationClipCreator"
description: "Public class TSWAnimationClipCreator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationClipCreator: NSObject
```

## Methods

### createRotationAnimation

```swift title="Declaration"
@objc(createRotationAnimation:axis:) public static func createRotationAnimation(
    _ period: CGFloat,
    axis: String,
) -> TSWAnimationClip
```

### createScaleAxisAnimation

```swift title="Declaration"
@objc(createScaleAxisAnimation:axis:) public static func createScaleAxisAnimation(
    _ period: CGFloat,
    axis: String,
) -> TSWAnimationClip
```

### createShakeAnimation

```swift title="Declaration"
@objc(createShakeAnimation:shakeScale:) public static func createShakeAnimation(
    _ duration: CGFloat,
    shakeScale: TSWVector3,
) -> TSWAnimationClip
```

### createVisibilityAnimation

```swift title="Declaration"
@objc(createVisibilityAnimation:) public static func createVisibilityAnimation(
    _ duration: CGFloat
) -> TSWAnimationClip
```

Defined in `Sources/ThreeObjC/Materials/TSWPostprocessingShaderFacades3.swift` and module `ThreeObjC`.

