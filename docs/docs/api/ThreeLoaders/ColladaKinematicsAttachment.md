---
title: "ColladaKinematicsAttachment"
sidebar_label: "ColladaKinematicsAttachment"
description: "A parsed kinematics attachment."
---

```swift title="Declaration"
public struct ColladaKinematicsAttachment: Sendable, Equatable
```

A parsed kinematics attachment.

## Properties

### joint

```swift title="Declaration"
public var joint: String = ""
/// Attachment transforms.
```

The attached joint identifier.

### transforms

```swift title="Declaration"
public var transforms: [ColladaKinematicsTransform] = []
```

### links

```swift title="Declaration"
public var links: [ColladaKinematicsLink] = []
```

Attached links.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

