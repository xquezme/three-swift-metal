---
title: "ColladaTransformEntry"
sidebar_label: "ColladaTransformEntry"
description: "A transform list entry used by kinematics."
---

```swift title="Declaration"
public struct ColladaTransformEntry: Sendable, Equatable
```

A transform list entry used by kinematics.

## Properties

### sid

```swift title="Declaration"
public var sid: String?
```

The transform side identifier.

### type

```swift title="Declaration"
public var type: String
```

The transform type name.

### obj

```swift title="Declaration"
public var obj: ColladaKinematicsTransformValue?
```

The matrix or vector value.

### angle

```swift title="Declaration"
public var angle: CGFloat?
```

The rotation angle in radians.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

