---
title: "NodeComputeStorageTextureBinding"
sidebar_label: "NodeComputeStorageTextureBinding"
description: "A storage texture binding in a generated compute program."
---

```swift title="Declaration"
public struct NodeComputeStorageTextureBinding
```

A storage texture binding in a generated compute program.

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

The texture binding index.

### node

```swift title="Declaration"
public let node: StorageTextureNode
```

The backing storage texture node.

### access

```swift title="Declaration"
public let access: String
```

The MSL access qualifier.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

