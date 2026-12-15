---
title: "Frustum"
sidebar_label: "Frustum"
description: "A frustum used to test what is inside a camera's field of view."
---

```swift title="Declaration"
public struct Frustum: Sendable, Equatable, Hashable
```

A frustum used to test what is inside a camera's field of view.

```js
const frustum = new THREE.Frustum();
frustum.setFromProjectionMatrix( camera.projectionMatrix );
const visible = frustum.intersectsSphere( sphere );
```

```swift
var frustum = Frustum()
frustum.setFromProjectionMatrix(camera.projectionMatrix)
let visible = frustum.intersectsSphere(sphere)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ p0: Plane = Plane(),
    _ p1: Plane = Plane(),
    _ p2: Plane = Plane(),
    _ p3: Plane = Plane(),
    _ p4: Plane = Plane(),
    _ p5: Plane = Plane(),
)
```

## Properties

### planes

```swift title="Declaration"
public var planes: [Plane]
```

The six planes that enclose the frustum.

## Methods

### set

```swift title="Declaration"
public mutating func set(
    _ p0: Plane,
    _ p1: Plane,
    _ p2: Plane,
    _ p3: Plane,
    _ p4: Plane,
    _ p5: Plane,
) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ frustum: Frustum) -> Self
```

### setFromProjectionMatrix

```swift title="Declaration"
public mutating func setFromProjectionMatrix(
    _ m: Matrix4,
    _ coordinateSystem: CoordinateSystem = WebGLCoordinateSystem,
    _ reversedDepth: Bool = false,
) -> Self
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

### clone

```swift title="Declaration"
public func clone() -> Frustum
```

Defined in `Sources/ThreeMath/Camera/Frustum.swift` and module `ThreeMath`.

