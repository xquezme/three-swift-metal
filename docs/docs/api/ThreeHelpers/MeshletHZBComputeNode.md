---
title: "MeshletHZBComputeNode"
sidebar_label: "MeshletHZBComputeNode"
description: "Descriptor of one hierarchical depth compute dispatch."
---

```swift title="Declaration"
public struct MeshletHZBComputeNode: Sendable, Equatable
```

Descriptor of one hierarchical depth compute dispatch.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The display name of the compute node.

### levelIndex

```swift title="Declaration"
public let levelIndex: Int
```

The index of the destination level.

### offset

```swift title="Declaration"
public let offset: Int
```

The offset of the destination level.

### width

```swift title="Declaration"
public let width: Int
```

The width of the destination level.

### height

```swift title="Declaration"
public let height: Int
```

The height of the destination level.

### count

```swift title="Declaration"
public var count: Int
```

The number of compute invocations.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

