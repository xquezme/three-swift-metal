---
title: "SculptorUtils"
sidebar_label: "SculptorUtils"
description: "Geometry and intersection helpers used by sculpting tools."
---

```swift title="Declaration"
public enum SculptorUtils
```

Geometry and intersection helpers used by sculpting tools.

```js
const t = SculptorUtils.intersectionRayTriangle( origin, direction, a, b, c, hit );
```

```swift
let t = SculptorUtils.intersectionRayTriangle(origin, direction, a, b, c, &hit)
```

## Properties

### TRI_INDEX

```swift title="Declaration"
public static let TRI_INDEX: UInt32 = 4_294_967_295
```

Sentinel triangle index.

### MAX_FLAG

```swift title="Declaration"
public static let MAX_FLAG: Int32 = 0x7fff_ffff
```

Maximum flag value.

## Methods

### getMemory

```swift title="Declaration"
public static func getMemory(_ byteLength: Int) -> Int
```

Returns a reusable memory buffer size, growing it when required.

### replaceElement

```swift title="Declaration"
public static func replaceElement<T: Equatable>(_ array: inout [T], _ oldValue: T, _ newValue: T)
```

Replaces the first element equal to `oldValue`.

### removeElement

```swift title="Declaration"
public static func removeElement<T: Equatable>(_ array: inout [T], _ value: T)
```

Removes the first occurrence of `value` by swapping with the last element.

### tidy

```swift title="Declaration"
public static func tidy(_ array: inout [Int])
```

Sorts and removes consecutive duplicate integers.

### sqrDist

```swift title="Declaration"
public static func sqrDist(_ a: Vector3, _ b: Vector3) -> CGFloat
```

Returns the squared distance between two points.

### intersectionRayTriangle

```swift title="Declaration"
public static func intersectionRayTriangle(
    _ origin: Vector3,
    _ direction: Vector3,
    _ v1: Vector3,
    _ v2: Vector3,
    _ v3: Vector3,
    _ vertInter: inout Vector3,
) -> CGFloat
```

Intersects a ray with a triangle and returns the ray distance, or `-1`.

### triangleInsideSphere

```swift title="Declaration"
public static func triangleInsideSphere(
    _ point: Vector3,
    _ radiusSquared: CGFloat,
    _ v1: Vector3,
    _ v2: Vector3,
    _ v3: Vector3,
) -> Bool
```

Returns whether the distance from a point to a triangle is below a squared radius.

### falloff

```swift title="Declaration"
public static func falloff(_ dist: CGFloat) -> CGFloat
```

Returns the quadratic falloff weight for a distance in `0...1`.

Defined in `Sources/ThreeHelpers/Generators/SculptorUtils.swift` and module `ThreeHelpers`.

