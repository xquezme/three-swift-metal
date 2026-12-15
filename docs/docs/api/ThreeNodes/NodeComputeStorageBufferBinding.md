---
title: "NodeComputeStorageBufferBinding"
sidebar_label: "NodeComputeStorageBufferBinding"
description: "A storage buffer binding in a generated compute program."
---

```swift title="Declaration"
public struct NodeComputeStorageBufferBinding
```

A storage buffer binding in a generated compute program.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The MSL parameter name.

### index

```swift title="Declaration"
public let index: Int
```

The buffer binding index.

### node

```swift title="Declaration"
public let node: StorageBufferNode
```

The backing storage buffer node.

### elementType

```swift title="Declaration"
public let elementType: String
```

The element type.

### isAtomic

```swift title="Declaration"
public let isAtomic: Bool
```

Whether the elements are atomic.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

