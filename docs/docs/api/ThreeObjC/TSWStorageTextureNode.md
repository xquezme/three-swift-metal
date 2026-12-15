---
title: "TSWStorageTextureNode"
sidebar_label: "TSWStorageTextureNode"
description: "Objective-C facade for StorageTextureNode."
---

```swift title="Declaration"
@MainActor @objc(TSWStorageTextureNode) public final class TSWStorageTextureNode: NSObject
```

Objective-C facade for StorageTextureNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: StorageTextureNode)
```

## Properties

### node

```swift title="Declaration"
public let node: StorageTextureNode
```

### isStorageTextureNode

```swift title="Declaration"
@objc public var isStorageTextureNode: Bool
```

### mipLevel

```swift title="Declaration"
@objc public var mipLevel: Int
```

## Methods

### toReadWrite

```swift title="Declaration"
@objc public func toReadWrite() -> TSWStorageTextureNode
```

### toReadOnly

```swift title="Declaration"
@objc public func toReadOnly() -> TSWStorageTextureNode
```

### toWriteOnly

```swift title="Declaration"
@objc public func toWriteOnly() -> TSWStorageTextureNode
```

### setSampler

```swift title="Declaration"
@objc public func setSampler(_ enabled: Bool) -> TSWStorageTextureNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

