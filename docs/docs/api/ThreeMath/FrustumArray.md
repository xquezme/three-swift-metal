---
title: "FrustumArray"
sidebar_label: "FrustumArray"
description: "A pool of frustums used to test visibility across an array camera's sub-cameras."
---

```swift title="Declaration"
public struct FrustumArray: Sendable, Equatable, Hashable
```

A pool of frustums used to test visibility across an array camera's sub-cameras.

```js
const frustumArray = new THREE.FrustumArray();
frustumArray.setFromArrayCamera( cameraArray );
const visible = frustumArray.intersectsSphere( sphere );
```

```swift
var frustumArray = FrustumArray()
frustumArray.setFromArrayCamera(cameraArray)
let visible = frustumArray.intersectsSphere(sphere)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### coordinateSystem

```swift title="Declaration"
public var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem
```

The coordinate system used by the cached frustums.

## Methods

### setFromArrayCamera

```swift title="Declaration"
public mutating func setFromArrayCamera(_ cameraArray: any ArrayCameraSource) -> Self
```

### getFrustum

```swift title="Declaration"
public func getFrustum(_ index: Int) -> Frustum?
```

### intersectsObject

```swift title="Declaration"
public func intersectsObject(_ object: any Object3DBoundsSource) -> Bool
```

### intersectsSprite

```swift title="Declaration"
public func intersectsSprite(_ sprite: any SpriteFrustumSource) -> Bool
```

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

### intersectsBox

```swift title="Declaration"
public func intersectsBox(_ box: Box3) -> Bool
```

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

### copy

```swift title="Declaration"
public mutating func copy(_ source: FrustumArray) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> FrustumArray
```

Defined in `Sources/ThreeMath/Camera/FrustumArray.swift` and module `ThreeMath`.

