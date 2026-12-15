---
title: "MeshletCulling"
sidebar_label: "MeshletCulling"
description: "The shared state of the batches in one render list."
---

```swift title="Declaration"
public final class MeshletCulling
```

The shared state of the batches in one render list.

```js
const culling = new MeshletCulling( capacity, { shadow, occlusion, boundsNode, view } );
```

```swift
let culling = MeshletCulling(capacity: .init(batches: 4, objects: 64))
```

## Initializers

### init

```swift title="Declaration"
public init(
    capacity: MeshletCullingCapacity = .init(),
    shadow: Bool = false,
    occlusion: MeshletOcclusion? = nil,
)
```

## Properties

### capacity

```swift title="Declaration"
public var capacity: MeshletCullingCapacity
```

The capacity of the shared buffers.

### shadow

```swift title="Declaration"
public var shadow: Bool
```

Whether the culling draws shadow casters.

### occlusion

```swift title="Declaration"
public var occlusion: MeshletOcclusion?
```

The occlusion data of the view.

### batches

```swift title="Declaration"
public private(set) var batches: [MeshletBatch] = []
```

The batches registered for culling.

## Methods

### add

```swift title="Declaration"
public func add(_ batch: MeshletBatch) -> Bool
```

Registers a batch.

### remove

```swift title="Declaration"
public func remove(_ batch: MeshletBatch)
```

Removes a batch.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the registered batches.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

