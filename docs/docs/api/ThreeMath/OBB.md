---
title: "OBB"
sidebar_label: "OBB"
description: "An oriented bounding box in 3D space."
---

```swift title="Declaration"
public final class OBB
```

An oriented bounding box in 3D space.

```js
const obb = new OBB();
```

```swift
let obb = OBB()
```

## Initializers

### init

```swift title="Declaration"
public init(
    center: Vector3 = Vector3(),
    halfSize: Vector3 = Vector3(),
    rotation: Matrix3 = Matrix3(),
)
```

Creates an oriented bounding box.

## Properties

### center

```swift title="Declaration"
public var center: Vector3
```

The center of the box.

### halfSize

```swift title="Declaration"
public var halfSize: Vector3
```

The positive half-width extents along each local axis.

### rotation

```swift title="Declaration"
public var rotation: Matrix3
```

The rotation of the box.

## Methods

### set

```swift title="Declaration"
public func set(center: Vector3, halfSize: Vector3, rotation: Matrix3) -> Self
```

Sets the box components and returns this box.

### copy

```swift title="Declaration"
public func copy(_ obb: OBB) -> Self
```

Copies the values of another box into this box.

### clone

```swift title="Declaration"
public func clone() -> OBB
```

Returns a copy of this box.

### getSize

```swift title="Declaration"
public func getSize(_ target: inout Vector3) -> Vector3
```

Stores the full size of the box in the target vector.

### clampPoint

```swift title="Declaration"
public func clampPoint(_ point: Vector3, _ target: inout Vector3) -> Vector3
```

Clamps a point to the bounds of this box.

### containsPoint

```swift title="Declaration"
public func containsPoint(_ point: Vector3) -> Bool
```

Returns whether a point lies inside this box.

### intersectsBox3

```swift title="Declaration"
public func intersectsBox3(_ box3: Box3) -> Bool
```

Returns whether an axis-aligned box intersects this box.

### intersectsSphere

```swift title="Declaration"
public func intersectsSphere(_ sphere: Sphere) -> Bool
```

Returns whether a bounding sphere intersects this box.

### intersectsOBB

```swift title="Declaration"
public func intersectsOBB(_ obb: OBB, epsilon: CGFloat = .ulpOfOne) -> Bool
```

Returns whether another oriented box intersects this box.

### intersectsPlane

```swift title="Declaration"
public func intersectsPlane(_ plane: Plane) -> Bool
```

Returns whether a plane intersects this box.

### intersectRay

```swift title="Declaration"
public func intersectRay(_ ray: Ray, _ target: inout Vector3) -> Vector3?
```

Returns the intersection point of a ray and this box, or `nil`.

### intersectsRay

```swift title="Declaration"
public func intersectsRay(_ ray: Ray) -> Bool
```

Returns whether a ray intersects this box.

### fromBox3

```swift title="Declaration"
public func fromBox3(_ box3: Box3) -> Self
```

Configures this box from an axis-aligned box.

### equals

```swift title="Declaration"
public func equals(_ obb: OBB) -> Bool
```

Returns whether two boxes are equal.

### applyMatrix4

```swift title="Declaration"
public func applyMatrix4(_ matrix: Matrix4) -> Self
```

Applies a transformation matrix to this box.

Defined in `Sources/ThreeMath/Math/OBB.swift` and module `ThreeMath`.

