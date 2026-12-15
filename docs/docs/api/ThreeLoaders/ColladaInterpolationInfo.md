---
title: "ColladaInterpolationInfo"
sidebar_label: "ColladaInterpolationInfo"
description: "Interpolation settings collected from animation channels."
---

```swift title="Declaration"
public struct ColladaInterpolationInfo: Sendable, Equatable
```

Interpolation settings collected from animation channels.

## Properties

### type

```swift title="Declaration"
public var type: String
```

The interpolation type name.

### uniform

```swift title="Declaration"
public var uniform: Bool
```

Whether all channels use the same interpolation.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

