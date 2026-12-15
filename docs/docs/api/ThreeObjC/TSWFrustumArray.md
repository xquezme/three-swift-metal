---
title: "TSWFrustumArray"
sidebar_label: "TSWFrustumArray"
description: "Public class TSWFrustumArray in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFrustumArray: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### coordinateSystem

```swift title="Declaration"
@objc public var coordinateSystem: TSWCoordinateSystem
```

## Methods

### setFromArrayCamera

```swift title="Declaration"
public func setFromArrayCamera(_ cameraArray: TSWArrayCameraSource) -> TSWFrustumArray
```

### getFrustum

```swift title="Declaration"
public func getFrustum(_ index: Int) -> TSWFrustum?
```

### intersectsObject

```swift title="Declaration"
public func intersectsObject(_ object: TSWObject3DBoundsSource) -> Bool
```

### intersectsSprite

```swift title="Declaration"
public func intersectsSprite(_ sprite: TSWSpriteFrustumSource) -> Bool
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: TSWSphere) -> Bool
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: TSWBox3) -> Bool
```

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: TSWVector3) -> Bool
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWFrustumArray) -> TSWFrustumArray
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWFrustumArray
```

### equals

```swift title="Declaration"
public func equals(_ other: TSWFrustumArray) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

