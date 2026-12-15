---
title: "ColladaKinematicsModel"
sidebar_label: "ColladaKinematicsModel"
description: "A parsed kinematics model."
---

```swift title="Declaration"
public struct ColladaKinematicsModel: Sendable, Equatable
```

A parsed kinematics model.

## Properties

### name

```swift title="Declaration"
public var name: String = ""
/// Joints keyed by side identifier.
```

The model name.

### joints

```swift title="Declaration"
public var joints: [String: ColladaKinematicsJoint] = [:]
```

### links

```swift title="Declaration"
public var links: [ColladaKinematicsLink] = []
```

Model links.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

