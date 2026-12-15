---
title: "TSWMD2CharacterComplex"
sidebar_label: "TSWMD2CharacterComplex"
description: "Public class TSWMD2CharacterComplex in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMD2CharacterComplex: NSObject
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

### maxSpeed

```swift title="Declaration"
@objc public var maxSpeed: CGFloat
```

### walkSpeed

```swift title="Declaration"
@objc public var walkSpeed: CGFloat
```

### crouchSpeed

```swift title="Declaration"
@objc public var crouchSpeed: CGFloat
```

### speed

```swift title="Declaration"
@objc public var speed: CGFloat
```

### bodyOrientation

```swift title="Declaration"
@objc public var bodyOrientation: CGFloat
```

### activeAnimation

```swift title="Declaration"
@objc public var activeAnimation: String?
```

### oldAnimation

```swift title="Declaration"
@objc public var oldAnimation: String?
```

### root

```swift title="Declaration"
@objc public var root: TSWObject3D
```

## Methods

### enableShadows

```swift title="Declaration"
@objc public func enableShadows(_ enable: Bool)
```

### setVisible

```swift title="Declaration"
@objc public func setVisible(_ enable: Bool)
```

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
@objc(setAnimation:) public func setAnimation(_ animationName: String)
```

### update

```swift title="Declaration"
@objc(updateDelta:) public func update(_ delta: CGFloat)
```

### updateBehaviors

```swift title="Declaration"
@objc(updateBehaviors) public func updateBehaviors()
```

### updateMovementModel

```swift title="Declaration"
@objc(updateMovementModelDelta:) public func updateMovementModel(_ delta: CGFloat)
```

### shareParts

```swift title="Declaration"
@objc(sharePartsWith:) public func shareParts(_ original: TSWMD2CharacterComplex)
```

Defined in `Sources/ThreeObjC/Loaders/TSWMD2CharacterComplex.swift` and module `ThreeObjC`.

