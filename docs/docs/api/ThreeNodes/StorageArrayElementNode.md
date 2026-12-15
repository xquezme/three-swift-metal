---
title: "StorageArrayElementNode"
sidebar_label: "StorageArrayElementNode"
description: "Accesses one element of a storage buffer node."
---

```swift title="Declaration"
public final class StorageArrayElementNode: ArrayElementNode
```

Accesses one element of a storage buffer node.

```js
const item = storageBuffer.element( instanceIndex );
```

```swift
let item = storageBuffer.element(instanceIndex)
```

## Properties

### storageBufferNode

```swift title="Declaration"
public var storageBufferNode: StorageBufferNode
```

The storage buffer node.

### isStorageArrayElementNode

```swift title="Declaration"
public var isStorageArrayElementNode: Bool
```

Whether this object is a storage array element node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

