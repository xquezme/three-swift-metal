---
title: "TSWRenderTransitionPass"
sidebar_label: "TSWRenderTransitionPass"
description: "Public class TSWRenderTransitionPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRenderTransitionPass: TSWPass
```

## Initializers

### init

```swift title="Declaration"
public init(sceneA: TSWScene, cameraA: TSWObject3D, sceneB: TSWScene, cameraB: TSWObject3D)
```

## Properties

### sceneA

```swift title="Declaration"
@objc public var sceneA: TSWScene
```

### cameraA

```swift title="Declaration"
@objc public var cameraA: TSWCamera
```

### sceneB

```swift title="Declaration"
@objc public var sceneB: TSWScene
```

### cameraB

```swift title="Declaration"
@objc public var cameraB: TSWCamera
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

### mixRatio

```swift title="Declaration"
@objc public var mixRatio: CGFloat
```

### useTexture

```swift title="Declaration"
@objc public var useTexture: Bool
```

### textureThreshold

```swift title="Declaration"
@objc public var textureThreshold: CGFloat
```

## Methods

### setTexture

```swift title="Declaration"
public func setTexture(_ texture: TSWTexture?)
```

### applyTextureThreshold

```swift title="Declaration"
public func applyTextureThreshold(_ value: CGFloat)
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

