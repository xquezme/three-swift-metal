---
title: "ColladaKinematicsTransformValue"
sidebar_label: "ColladaKinematicsTransformValue"
description: "A kinematics transform value."
---

```swift title="Declaration"
public enum ColladaKinematicsTransformValue: Sendable, Equatable
```

A kinematics transform value.

## Enumeration Cases

### matrix

```swift title="Declaration"
case matrix(Matrix4)
```

A 4x4 matrix value.

### vector

```swift title="Declaration"
case vector(Vector3)
```

A 3D vector value.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

