---
title: "MeshletCullingCapacity"
sidebar_label: "MeshletCullingCapacity"
description: "The capacity of a meshlet culling pass."
---

```swift title="Declaration"
public struct MeshletCullingCapacity: Sendable, Equatable
```

The capacity of a meshlet culling pass.

## Properties

### batches

```swift title="Declaration"
public var batches: Int
```

The maximum number of batches.

### objects

```swift title="Declaration"
public var objects: Int
```

The maximum number of objects.

### queue

```swift title="Declaration"
public var queue: Int
```

The maximum number of work queue items.

### clusters

```swift title="Declaration"
public var clusters: Int
```

The maximum number of clusters drawn in a frame.

### visibility

```swift title="Declaration"
public var visibility: Int
```

The maximum number of visibility entries.

### chunks

```swift title="Declaration"
public var chunks: Int
```

The maximum number of chunks.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

