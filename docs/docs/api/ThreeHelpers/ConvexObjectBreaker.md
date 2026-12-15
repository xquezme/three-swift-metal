---
title: "ConvexObjectBreaker"
sidebar_label: "ConvexObjectBreaker"
description: "Breaks convex meshes into pieces around impact points and planes."
---

```swift title="Declaration"
public final class ConvexObjectBreaker
```

Breaks convex meshes into pieces around impact points and planes.

```js
const breaker = new ConvexObjectBreaker();
breaker.prepareBreakableObject( object, 10, velocity, angularVelocity, true );
```

```swift
let breaker = ConvexObjectBreaker()
breaker.prepareBreakableObject(object, mass: 10, velocity: v, angularVelocity: a, breakable: true)
```

## Nested Types

### CutResult

```swift title="Declaration"
public struct CutResult
```

Output of a plane cut operation.

#### Properties

##### object1

```swift title="Declaration"
public var object1: Mesh?
```

##### object2

```swift title="Declaration"
public var object2: Mesh?
```

### BreakableData

```swift title="Declaration"
public struct BreakableData: Sendable
```

#### Properties

##### mass

```swift title="Declaration"
public var mass: CGFloat
```

##### velocity

```swift title="Declaration"
public var velocity: Vector3
```

##### angularVelocity

```swift title="Declaration"
public var angularVelocity: Vector3
```

##### breakable

```swift title="Declaration"
public var breakable: Bool
```

## Initializers

### init

```swift title="Declaration"
public init(minSizeForBreak: CGFloat = 1.4, smallDelta: CGFloat = 0.0001)
```

## Properties

### minSizeForBreak

```swift title="Declaration"
public let minSizeForBreak: CGFloat
```

### smallDelta

```swift title="Declaration"
public let smallDelta: CGFloat
```

### segments

```swift title="Declaration"
public var segments: [Bool]
```

### tempLine1

```swift title="Declaration"
public var tempLine1 = Line3()
```

### tempPlane1

```swift title="Declaration"
public var tempPlane1 = Plane()
```

### tempPlane2

```swift title="Declaration"
public var tempPlane2 = Plane()
```

### tempPlane_Cut

```swift title="Declaration"
public var tempPlane_Cut = Plane()
```

### tempVector3

```swift title="Declaration"
public var tempVector3 = Vector3()
```

### breakableData

```swift title="Declaration"
public private(set) var breakableData: [ObjectIdentifier: BreakableData] = [:]
```

## Methods

### prepareBreakableObject

```swift title="Declaration"
public func prepareBreakableObject(
    _ object: Object3D,
    mass: CGFloat,
    velocity: Vector3,
    angularVelocity: Vector3,
    breakable: Bool,
)
```

Marks an object as breakable with physics state.

### subdivideByImpact

```swift title="Declaration"
public func subdivideByImpact(
    _ object: Mesh,
    pointOfImpact: Vector3,
    normal: Vector3,
    maxRadialIterations: Int,
    maxRandomIterations: Int,
) -> [Mesh]
```

Subdivides a breakable object around an impact point.

### cutByPlane

```swift title="Declaration"
public func cutByPlane(_ object: Mesh, plane: Plane, output: inout CutResult) -> Int
```

Cuts a mesh by a plane and returns the two sides.

### cutByPlane (2)

```swift title="Declaration"
public func cutByPlane(_ object: Mesh, plane: Plane) -> Int
```

Cuts a mesh by a plane into a chosen output side.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexObjectBreaker.swift` and module `ThreeHelpers`.

