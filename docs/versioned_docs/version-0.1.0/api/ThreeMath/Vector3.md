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
public init(_ x: Float = 0, _ y: Float = 0, _ z: Float = 0)
```

## Properties

### x

```swift title="Declaration"
public var x: Float
```

The x value of this vector.

### y

```swift title="Declaration"
public var y: Float
```

The y value of this vector.

### z

```swift title="Declaration"
public var z: Float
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
public mutating func set(_ x: Float, _ y: Float, _ z: Float) -> Self
```

### set (2)

```swift title="Declaration"
public mutating func set(_ x: Float, _ y: Float) -> Self
```

### setScalar

```swift title="Declaration"
public mutating func setScalar(_ scalar: Float) -> Self
```

### setX

```swift title="Declaration"
public mutating func setX(_ x: Float) -> Self
```

### setY

```swift title="Declaration"
public mutating func setY(_ y: Float) -> Self
```

### setZ

```swift title="Declaration"
public mutating func setZ(_ z: Float) -> Self
```

### setComponent

```swift title="Declaration"
public mutating func setComponent(_ index: Int, _ value: Float) throws -> Self
```

### getComponent

```swift title="Declaration"
public func getComponent(_ index: Int) throws -> Float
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
public mutating func addScalar(_ s: Float) -> Self
```

### addVectors

```swift title="Declaration"
public mutating func addVectors(_ a: Vector3, _ b: Vector3) -> Self
```

### addScaledVector

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector3, _ s: Float) -> Self
```

### addScaledVector (2)

```swift title="Declaration"
public mutating func addScaledVector(_ v: Vector4, _ s: Float) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ v: Vector3) -> Self
```

### subScalar

```swift title="Declaration"
public mutating func subScalar(_ s: Float) -> Self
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
public mutating func multiplyScalar(_ scalar: Float) -> Self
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
public mutating func applyAxisAngle(_ axis: Vector3, _ angle: Float) -> Self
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
public mutating func divideScalar(_ scalar: Float) -> Self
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
public mutating func clampScalar(_ minVal: Float, _ maxVal: Float) -> Self
```

### clampLength

```swift title="Declaration"
public mutating func clampLength(_ min: Float, _ max: Float) -> Self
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
public func dot(_ v: Vector3) -> Float
```

### lengthSq

```swift title="Declaration"
public func lengthSq() -> Float
```

### length

```swift title="Declaration"
public func length() -> Float
```

### manhattanLength

```swift title="Declaration"
public func manhattanLength() -> Float
```

### normalize

```swift title="Declaration"
public mutating func normalize() -> Self
```

### setLength

```swift title="Declaration"
public mutating func setLength(_ length: Float = .nan) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ v: Vector3, _ alpha: Float) -> Self
```

### lerpVectors

```swift title="Declaration"
public mutating func lerpVectors(_ v1: Vector3, _ v2: Vector3, _ alpha: Float) -> Self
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
public func angleTo(_ v: Vector3) -> Float
```

### distanceTo

```swift title="Declaration"
public func distanceTo(_ v: Vector3) -> Float
```

### distanceToSquared

```swift title="Declaration"
public func distanceToSquared(_ v: Vector3) -> Float
```

### manhattanDistanceTo

```swift title="Declaration"
public func manhattanDistanceTo(_ v: Vector3) -> Float
```

### setFromSpherical

```swift title="Declaration"
public mutating func setFromSpherical(_ s: Spherical) -> Self
```

### setFromSphericalCoords

```swift title="Declaration"
public mutating func setFromSphericalCoords(_ radius: Float, _ phi: Float, _ theta: Float) -> Self
```

### setFromCylindrical

```swift title="Declaration"
public mutating func setFromCylindrical(_ c: Cylindrical) -> Self
```

### setFromCylindricalCoords

```swift title="Declaration"
public mutating func setFromCylindricalCoords(_ radius: Float, _ theta: Float, _ y: Float) -> Self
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
public mutating func fromArray(_ array: [Float], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [Float]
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
public func makeIterator() -> IndexingIterator<[Float]>
```

Defined in `Sources/ThreeMath/Vector3.swift` and module `ThreeMath`.

