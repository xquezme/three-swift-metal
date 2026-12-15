---
title: "ColladaKinematicsTransform"
sidebar_label: "ColladaKinematicsTransform"
description: "A parsed kinematics transform."
---

```swift title="Declaration"
public struct ColladaKinematicsTransform: Sendable, Equatable
```

A parsed kinematics transform.

## Properties

### type

```swift title="Declaration"
public var type: String = ""
/// The transform value.
```

The transform element name.

### obj

```swift title="Declaration"
public var obj: ColladaKinematicsTransformValue?
```

### angle

```swift title="Declaration"
public var angle: CGFloat?
```

The rotation angle in radians.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

