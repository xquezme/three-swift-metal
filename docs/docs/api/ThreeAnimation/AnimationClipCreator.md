---
title: "AnimationClipCreator"
sidebar_label: "AnimationClipCreator"
description: "Factory methods for common procedural animation clips."
---

```swift title="Declaration"
public enum AnimationClipCreator
```

Factory methods for common procedural animation clips.

```js
const clip = AnimationClipCreator.CreateRotationAnimation( 100, 'y' );
```

```swift
let clip = AnimationClipCreator.CreateRotationAnimation(100, "y")
```

## Methods

### CreateRotationAnimation

```swift title="Declaration"
public static func CreateRotationAnimation(_ period: CGFloat, _ axis: String = "x") -> AnimationClip
```

Creates a rotation animation around one axis.

### CreateScaleAxisAnimation

```swift title="Declaration"
public static func CreateScaleAxisAnimation(_ period: CGFloat, _ axis: String = "x") -> AnimationClip
```

Creates a scale animation along one axis.

### CreateShakeAnimation

```swift title="Declaration"
public static func CreateShakeAnimation(_ duration: CGFloat, _ shakeScale: Vector3) -> AnimationClip
```

Creates a random positional shake animation.

### CreatePulsationAnimation

```swift title="Declaration"
public static func CreatePulsationAnimation(_ duration: CGFloat, _ pulseScale: Vector3) -> AnimationClip
```

Creates a random uniform pulse animation.

### CreateVisibilityAnimation

```swift title="Declaration"
public static func CreateVisibilityAnimation(_ duration: CGFloat) -> AnimationClip
```

Creates a visibility toggle animation.

### CreateMaterialColorAnimation

```swift title="Declaration"
public static func CreateMaterialColorAnimation(_ duration: CGFloat, _ colors: [Color]) -> AnimationClip
```

Creates a material color animation from a sequence of colors.

Defined in `Sources/ThreeAnimation/Mixer/AnimationClipCreator.swift` and module `ThreeAnimation`.

