---
title: "MeshletBatchInstance"
sidebar_label: "MeshletBatchInstance"
description: "One object instance stored by a meshlet batch."
---

```swift title="Declaration"
public struct MeshletBatchInstance: Sendable, Equatable
```

One object instance stored by a meshlet batch.

## Properties

### objectID

```swift title="Declaration"
public let objectID: Int
```

The ID of the source object.

### instanceIndex

```swift title="Declaration"
public let instanceIndex: Int
```

The instance index in a source instanced mesh.

### matrixWorld

```swift title="Declaration"
public let matrixWorld: Matrix4
```

The world matrix of the instance.

### previousMatrixWorld

```swift title="Declaration"
public let previousMatrixWorld: Matrix4
```

The world matrix of the instance in the previous frame.

### instanceColor

```swift title="Declaration"
public let instanceColor: Color?
```

The color of the instance, if the source has instance colors.

### frustumCulled

```swift title="Declaration"
public let frustumCulled: Bool
```

Whether the instance is frustum culled.

### requestedLevel

```swift title="Declaration"
public let requestedLevel: Int?
```

An optional requested level of detail.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

