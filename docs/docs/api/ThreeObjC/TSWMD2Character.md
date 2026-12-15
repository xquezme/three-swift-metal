---
title: "TSWMD2Character"
sidebar_label: "TSWMD2Character"
description: "Public class TSWMD2Character in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMD2Character: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### scale

```swift title="Declaration"
@objc public var scale: CGFloat
```

### animationFPS

```swift title="Declaration"
@objc public var animationFPS: CGFloat
```

### root

```swift title="Declaration"
@objc public var root: TSWObject3D
```

### activeAnimationClipName

```swift title="Declaration"
@objc public var activeAnimationClipName: String?
```

## Methods

### setPlaybackRate

```swift title="Declaration"
@objc(setPlaybackRate:) public func setPlaybackRate(_ rate: CGFloat)
```

### setWireframe

```swift title="Declaration"
@objc(setWireframe:) public func setWireframe(_ wireframeEnabled: Bool)
```

### setSkin

```swift title="Declaration"
@objc(setSkin:) public func setSkin(_ index: Int)
```

### setWeapon

```swift title="Declaration"
@objc(setWeapon:) public func setWeapon(_ index: Int)
```

### setAnimation

```swift title="Declaration"
@objc(setAnimation:) public func setAnimation(_ clipName: String)
```

### update

```swift title="Declaration"
@objc public func update(_ delta: CGFloat)
```

### loadParts

```swift title="Declaration"
public func loadParts(
    baseUrl: String,
    body: String,
    skins: [String],
    weaponFiles: [String],
    weaponSkins: [String],
    completion: @escaping (NSError?) -> Void,
)
```

Defined in `Sources/ThreeObjC/Loaders/TSWMD2Character.swift` and module `ThreeObjC`.

