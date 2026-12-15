---
title: "ColladaKinematicsJoint"
sidebar_label: "ColladaKinematicsJoint"
description: "A parsed kinematics joint."
---

```swift title="Declaration"
public struct ColladaKinematicsJoint: Sendable, Equatable
```

A parsed kinematics joint.

## Properties

### sid

```swift title="Declaration"
public var sid: String?
```

The joint side identifier.

### name

```swift title="Declaration"
public var name: String = ""
/// The joint axis.
```

The joint name.

### axis

```swift title="Declaration"
public var axis: Vector3 = Vector3()
```

### limits

```swift title="Declaration"
public var limits: ColladaJointLimits = ColladaJointLimits()
```

The joint limits.

### type

```swift title="Declaration"
public var type: String = ""
/// Whether the joint is static.
```

The joint type.

### isStatic

```swift title="Declaration"
public var isStatic: Bool = false
```

### zeroPosition

```swift title="Declaration"
public var zeroPosition: CGFloat = 0
```

The zero position.

### middlePosition

```swift title="Declaration"
public var middlePosition: CGFloat = 0
```

The middle position.

### static

```swift title="Declaration"
public var `static`: Bool
```

The `static` property name used by Three.js.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

