---
title: "Line3"
sidebar_label: "Line3"
description: "A line segment in 3D space represented by a start and an end point."
---

```swift title="Declaration"
public struct Line3: Sendable, Equatable, Hashable
```

A line segment in 3D space represented by a start and an end point.

```js
const line = new THREE.Line3( new THREE.Vector3( 0, 0, 0 ), new THREE.Vector3( 1, 1, 1 ) );
const center = line.getCenter( new THREE.Vector3() );
```

```swift
let line = Line3(Vector3(0, 0, 0), Vector3(1, 1, 1))
var center = Vector3()
line.getCenter(&center)
```

## Initializers

### init

```swift title="Declaration"
public init(_ start: Vector3 = Vector3(), _ end: Vector3 = Vector3())
```

## Properties

### start

```swift title="Declaration"
public var start: Vector3
```

Start of the line segment.

### end

```swift title="Declaration"
public var end: Vector3
```

End of the line segment.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ start: Vector3, _ end: Vector3) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ line: Line3) -> Self
```

### getCenter

```swift title="Declaration"
public func getCenter(_ target: inout Vector3) -> Vector3
```

### delta

```swift title="Declaration"
public func delta(_ target: inout Vector3) -> Vector3
```

### distanceSq

```swift title="Declaration"
public func distanceSq() -> Float
```

### distance

```swift title="Declaration"
public func distance() -> Float
```

### at

```swift title="Declaration"
public func at(_ t: Float, _ target: inout Vector3) -> Vector3
```

### closestPointToPointParameter

```swift title="Declaration"
public func closestPointToPointParameter(_ point: Vector3, _ clampToLine: Bool) -> Float
```

### closestPointToPoint

```swift title="Declaration"
public func closestPointToPoint(_ point: Vector3, _ clampToLine: Bool, _ target: inout Vector3) -> Vector3
```

### distanceSqToLine3

```swift title="Declaration"
public func distanceSqToLine3(_ line: Line3) -> Float
```

### distanceSqToLine3 (2)

```swift title="Declaration"
public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3) -> Float
```

### distanceSqToLine3 (3)

```swift title="Declaration"
public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3, _ c2: inout Vector3) -> Float
```

### distanceSqToLine3 (4)

```swift title="Declaration"
public func distanceSqToLine3(_ line: Line3, _ c1: inout Vector3?, _ c2: inout Vector3?) -> Float
```

### applyMatrix4

```swift title="Declaration"
public mutating func applyMatrix4(_ matrix: Matrix4) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ line: Line3) -> Bool
```

### clone

```swift title="Declaration"
public func clone() -> Line3
```

Defined in `Sources/ThreeMath/Line3.swift` and module `ThreeMath`.

