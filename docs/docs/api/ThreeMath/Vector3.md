---
title: "Vector3"
sidebar_label: "Vector3"
description: "Class representing a 3D vector."
---

```swift title="Declaration"
public struct Vector3: Sendable, Equatable, Hashable, Sequence
```

Class representing a 3D vector.

```js
const a = new THREE.Vector3( 0, 1, 0 );
const b = new THREE.Vector3();
const d = a.distanceTo( b );
```

```swift
var a = Vector3(0, 1, 0)
let b = Vector3()
let d = a.distanceTo(b)
```

## Initializers

### init

```swift title="Declaration"
public init(_ x: CGFloat = 0, _ y: CGFloat = 0, _ z: CGFloat = 0)
```

## Properties

### x

```swift title="Declaration"
public var x: CGFloat
```

The x value of this vector.

### y

```swift title="Declaration"
public var y: CGFloat
```

The y value of this vector.

### z

```swift title="Declaration"
public var z: CGFloat
```

The z value of this vector.

### isVector3

```swift title="Declaration"
public var isVector3: Bool
```

The type flag corresponding to Three.js `isVector3`.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self
```

### set (2)

```swift title="Declaration"
public mutating func set(_ x: CGFloat, _ y: CGFloat) -> Self
```

### setScalar

```swift title="Declaration"
public mutating func setScalar(_ scalar: CGFloat) -> Self
```

### setX

```swift title="Declaration"
public mutating func setX(_ x: CGFloat) -> Self
```

### setY

```swift title="Declaration"
public mutating func setY(_ y: CGFloat) -> Self
```

### setZ

```swift title="Declaration"
public mutating func setZ(_ z: CGFloat) -> Self
```

### setComponent

```swift title="Declaration"
public mutating func setComponent(_ index: Int, _ value: CGFloat) throws -> Self
```

### getComponent

```swift title="Declaration"
public func getComponent(_ index: Int) throws -> CGFloat
```

### clone

```swift title="Declaration"
public func clone() -> Vector3
```

### copy

```swift title="Declaration"
public mutating func copy(_ v: Vector3) -> Self
```

### add

```swift title="Declaration"
public mutating func add(_ v: Vector3) -> Self
```

### addScalar

```swift title="Declaration"
public mutating func addScalar(_ s: CGFloat) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector3, _ b: Vector3) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector3, _ s: CGFloat) -> Self
```

### addScaledVector (2)

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector4, _ s: CGFloat) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector3) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: CGFloat) -> Self
```

### subVectors

```swift title="Declaration"
public mutating func subVectors(_ a: Vector3, _ b: Vector3) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ v: Vector3) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ scalar: CGFloat) -> Self
```

### multiplyVectors

```swift title="Declaration"
public mutating func multiplyVectors(_ a: Vector3, _ b: Vector3) -> Self
```

### applyEuler

```swift title="Declaration"
public mutating func applyEuler(_ euler: Euler) -> Self
```

### applyAxisAngle

```swift title="Declaration"
public mutating func applyAxisAngle(_ axis: Vector3, _ angle: CGFloat) -> Self
```

### applyMatrix3

```swift title="Declaration"
public mutating func applyMatrix3(_ m: Matrix3) -> Self
```

### applyNormalMatrix

```swift title="Declaration"
public mutating func applyNormalMatrix(_ m: Matrix3) -> Self
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ m: Matrix4) -> Self
```

### applyQuaternion

```swift title="Declaration"
public mutating func applyQuaternion(_ q: Quaternion) -> Self
```

### project

```swift title="Declaration"
public mutating func project(_ camera: any CameraMatrixSource) -> Self
```

### unproject

```swift title="Declaration"
public mutating func unproject(_ camera: any CameraMatrixSource) -> Self
```

### transformDirection

```swift title="Declaration"
public mutating func transformDirection(_ m: Matrix4) -> Self
```

### divide

```swift title="Declaration"
public mutating func divide(_ v: Vector3) -> Self
```

### divideScalar

```swift title="Declaration"
public mutating func divideScalar(_ scalar: CGFloat) -> Self
```

### min

```swift title="Declaration"
public mutating func min(_ v: Vector3) -> Self
```

### max

```swift title="Declaration"
public mutating func max(_ v: Vector3) -> Self
```

### clamp

```swift title="Declaration"
public mutating func clamp(_ min: Vector3, _ max: Vector3) -> Self
```

### clampScalar

```swift title="Declaration"
public mutating func clampScalar(_ minVal: CGFloat, _ maxVal: CGFloat) -> Self
```

### clampLength

```swift title="Declaration"
public mutating func clampLength(_ min: CGFloat, _ max: CGFloat) -> Self
```

### floor

```swift title="Declaration"
public mutating func floor() -> Self
```

### ceil

```swift title="Declaration"
public mutating func ceil() -> Self
```

### round

```swift title="Declaration"
public mutating func round() -> Self
```

### roundToZero

```swift title="Declaration"
public mutating func roundToZero() -> Self
```

### negate

```swift title="Declaration"
public mutating func negate() -> Self
```

### dot

```swift title="Declaration"
public func dot(_ v: Vector3) -> CGFloat
```

### lengthSq

```swift title="Declaration"
public func lengthSq() -> CGFloat
```

### length

```swift title="Declaration"
public func length() -> CGFloat
```

### manhattanLength

```swift title="Declaration"
public func manhattanLength() -> CGFloat
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: CGFloat = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector3, _ alpha: CGFloat) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector3, _ v2: Vector3, _ alpha: CGFloat) -> Self
```

### cross

```swift title="Declaration"
public mutating func cross(_ v: Vector3) -> Self
```

### crossVectors

```swift title="Declaration"
public mutating func crossVectors(_ a: Vector3, _ b: Vector3) -> Self
```

### projectOnVector

```swift title="Declaration"
public mutating func projectOnVector(_ v: Vector3) -> Self
```

### projectOnPlane

```swift title="Declaration"
public mutating func projectOnPlane(_ planeNormal: Vector3) -> Self
```

### reflect

```swift title="Declaration"
public mutating func reflect(_ normal: Vector3) -> Self
```

### angleTo

```swift title="Declaration"
public func angleTo(_ v: Vector3) -> CGFloat
```

### distanceTo

```swift title="Declaration"
public func distanceTo(_ v: Vector3) -> CGFloat
```

### distanceToSquared

```swift title="Declaration"
public func distanceToSquared(_ v: Vector3) -> CGFloat
```

### manhattanDistanceTo

```swift title="Declaration"
public func manhattanDistanceTo(_ v: Vector3) -> CGFloat
```

### setFromSpherical

```swift title="Declaration"
public mutating func setFromSpherical(_ s: Spherical) -> Self
```

### setFromSphericalCoords

```swift title="Declaration"
public mutating func setFromSphericalCoords(_ radius: CGFloat, _ phi: CGFloat, _ theta: CGFloat) -> Self
```

### setFromCylindrical

```swift title="Declaration"
public mutating func setFromCylindrical(_ c: Cylindrical) -> Self
```

### setFromCylindricalCoords

```swift title="Declaration"
public mutating func setFromCylindricalCoords(_ radius: CGFloat, _ theta: CGFloat, _ y: CGFloat) -> Self
```

### setFromMatrixPosition

```swift title="Declaration"
public mutating func setFromMatrixPosition(_ m: Matrix4) -> Self
```

### setFromMatrixScale

```swift title="Declaration"
public mutating func setFromMatrixScale(_ m: Matrix4) -> Self
```

### setFromMatrixColumn

```swift title="Declaration"
public mutating func setFromMatrixColumn(_ m: Matrix4, _ index: Int) -> Self
```

### setFromMatrix3Column

```swift title="Declaration"
public mutating func setFromMatrix3Column(_ m: Matrix3, _ index: Int) -> Self
```

### setFromEuler

```swift title="Declaration"
public mutating func setFromEuler(_ e: Euler) -> Self
```

### setFromColor

```swift title="Declaration"
public mutating func setFromColor(_ c: Color) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ v: Vector3) -> Bool
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [CGFloat], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [CGFloat], _ offset: Int = 0) -> [CGFloat]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [CGFloat]
```

### fromBufferAttribute

```swift title="Declaration"
public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self
```

### random

```swift title="Declaration"
public mutating func random() -> Self
```

### randomDirection

```swift title="Declaration"
public mutating func randomDirection() -> Self
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[CGFloat]>
```

Defined in `Sources/ThreeMath/Math/Vector3.swift` and module `ThreeMath`.

