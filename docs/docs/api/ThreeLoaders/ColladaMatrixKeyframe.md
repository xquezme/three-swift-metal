---
title: "ColladaMatrixKeyframe"
sidebar_label: "ColladaMatrixKeyframe"
description: "A matrix animation keyframe with optional matrix elements."
---

```swift title="Declaration"
public struct ColladaMatrixKeyframe: Sendable, Equatable
```

A matrix animation keyframe with optional matrix elements.

## Properties

### time

```swift title="Declaration"
public var time: CGFloat
```

The keyframe time.

### value

```swift title="Declaration"
public var value: [CGFloat?]
```

The matrix elements with missing entries.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

