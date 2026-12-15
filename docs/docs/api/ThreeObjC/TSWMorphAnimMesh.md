---
title: "TSWMorphAnimMesh"
sidebar_label: "TSWMorphAnimMesh"
description: "Public class TSWMorphAnimMesh in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMorphAnimMesh: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(geometry: TSWGeometry, material: TSWMaterial)
```

## Properties

### activeAction

```swift title="Declaration"
@objc public var activeAction: TSWAnimationAction?
```

### mixerTimeScale

```swift title="Declaration"
@objc public var mixerTimeScale: CGFloat
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

## Methods

### setDirectionForward

```swift title="Declaration"
@objc public func setDirectionForward()
```

### setDirectionBackward

```swift title="Declaration"
@objc public func setDirectionBackward()
```

### playAnimation

```swift title="Declaration"
public func playAnimation(_ label: String, fps: CGFloat) throws
```

### updateAnimation

```swift title="Declaration"
public func updateAnimation(_ delta: CGFloat)
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

