---
title: "Euler"
sidebar_label: "Euler"
description: "A class representing Euler angles."
---

```swift title="Declaration"
public struct Euler: Sendable, Equatable, Hashable, Sequence
```

A class representing Euler angles.

```js
const a = new THREE.Euler( 0, 1, 1.57, 'XYZ' );
const b = new THREE.Vector3( 1, 0, 1 );
b.applyEuler( a );
```

```swift
let a = Euler(0, 1, 1.57, .xyz)
var b = Vector3(1, 0, 1)
b.applyEuler(a)
```

## Properties

### DEFAULT_ORDER

```swift title="Declaration"
public static let DEFAULT_ORDER: EulerOrder = .xyz
```

The default Euler angle order.

### x

```swift title="Declaration"
public var x: CGFloat
```

The angle of the x axis in radians.

### y

```swift title="Declaration"
public var y: CGFloat
```

The angle of the y axis in radians.

### z

```swift title="Declaration"
public var z: CGFloat
```

The angle of the z axis in radians.

### order

```swift title="Declaration"
public var order: EulerOrder
```

The order in which rotations are applied.

### isEuler

```swift title="Declaration"
public var isEuler: Bool
```

The type flag corresponding to Three.js `isEuler`.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ order: EulerOrder? = nil) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Euler
```

### copy

```swift title="Declaration"
public mutating func copy(_ euler: Euler) -> Self
```

### setFromRotationMatrix

```swift title="Declaration"
public mutating func setFromRotationMatrix(
    _ m: Matrix4,
    _ order: EulerOrder? = nil,
    _ update: Bool = true,
) -> Self
```

### setFromQuaternion

```swift title="Declaration"
public mutating func setFromQuaternion(
    _ q: Quaternion,
    _ order: EulerOrder? = nil,
    _ update: Bool = true,
) -> Self
```

### setFromVector3

```swift title="Declaration"
public mutating func setFromVector3(_ v: Vector3, _ order: EulerOrder? = nil) -> Self
```

### reorder

```swift title="Declaration"
public mutating func reorder(_ newOrder: EulerOrder? = nil) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ euler: Euler) -> Bool
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [Any]) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [Any], _ offset: Int = 0) -> [Any]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [Any]
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[Any]>
```

Defined in `Sources/ThreeMath/Math/Euler.swift` and module `ThreeMath`.

