---
title: "MeshletLevel"
sidebar_label: "MeshletLevel"
description: "One simplified level of detail of a clustered geometry."
---

```swift title="Declaration"
public struct MeshletLevel: Sendable, Equatable
```

One simplified level of detail of a clustered geometry.

## Properties

### triangles

```swift title="Declaration"
public var triangles: [MeshletTriangle]
```

The triangles of the level.

### clusters

```swift title="Declaration"
public var clusters: [MeshletCluster]
```

The clusters of the level.

### error

```swift title="Declaration"
public var error: CGFloat
```

The accumulated simplification error in world units.

### targetRatio

```swift title="Declaration"
public var targetRatio: CGFloat
```

The target triangle ratio of the level.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

