---
title: "ColladaKinematicsLink"
sidebar_label: "ColladaKinematicsLink"
description: "A parsed kinematics link."
---

```swift title="Declaration"
public struct ColladaKinematicsLink: Sendable, Equatable
```

A parsed kinematics link.

## Properties

### sid

```swift title="Declaration"
public var sid: String?
```

The link side identifier.

### name

```swift title="Declaration"
public var name: String = ""
/// Full attachments.
```

The link name.

### attachments

```swift title="Declaration"
public var attachments: [ColladaKinematicsAttachment] = []
```

### transforms

```swift title="Declaration"
public var transforms: [ColladaKinematicsTransform] = []
```

Link transforms.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

