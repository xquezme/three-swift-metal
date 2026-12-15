---
title: "TSWAnimationMixer"
sidebar_label: "TSWAnimationMixer"
description: "Public class TSWAnimationMixer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationMixer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(root: TSWObject3D)
```

## Properties

### time

```swift title="Declaration"
@objc public var time: CGFloat
```

### timeScale

```swift title="Declaration"
@objc public var timeScale: CGFloat
```

## Methods

### clipAction

```swift title="Declaration"
@objc(clipActionWithClip:) public func clipAction(with clip: TSWAnimationClip) -> TSWAnimationAction
```

### clipAction (2)

```swift title="Declaration"
@objc(clipActionWithClip:root:) public func clipAction(
    with clip: TSWAnimationClip,
    root: TSWObject3D,
) -> TSWAnimationAction
```

### clipAction (3)

```swift title="Declaration"
@objc(clipActionWithName:) public func clipAction(withName name: String) -> TSWAnimationAction?
```

### existingAction

```swift title="Declaration"
@objc(existingActionWithClip:) public func existingAction(with clip: TSWAnimationClip) -> TSWAnimationAction?
```

### update

```swift title="Declaration"
@objc public func update(_ deltaTime: CGFloat)
```

### setMixerTime

```swift title="Declaration"
@objc(setMixerTime:) public func setMixerTime(_ time: CGFloat)
```

### stopAllAction

```swift title="Declaration"
@objc public func stopAllAction()
```

### uncacheClip

```swift title="Declaration"
@objc public func uncacheClip(_ clip: TSWAnimationClip)
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimation.swift` and module `ThreeObjC`.

