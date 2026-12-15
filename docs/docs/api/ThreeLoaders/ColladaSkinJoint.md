---
title: "ColladaSkinJoint"
sidebar_label: "ColladaSkinJoint"
description: "A skin joint with its inverse bind matrix."
---

```swift title="Declaration"
public struct ColladaSkinJoint: Sendable, Equatable
```

A skin joint with its inverse bind matrix.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The joint name.

### boneInverse

```swift title="Declaration"
public var boneInverse: Matrix4
```

The inverse bind matrix.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

