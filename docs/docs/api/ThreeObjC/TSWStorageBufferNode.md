---
title: "TSWStorageBufferNode"
sidebar_label: "TSWStorageBufferNode"
description: "Objective-C facade for StorageBufferNode."
---

```swift title="Declaration"
@MainActor @objc(TSWStorageBufferNode) public final class TSWStorageBufferNode: NSObject
```

Objective-C facade for StorageBufferNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: StorageBufferNode)
```

### init (2)

```swift title="Declaration"
@objc public init(count: Int, type: String)
```

## Properties

### node

```swift title="Declaration"
public let node: StorageBufferNode
```

### value

```swift title="Declaration"
@objc public var value: TSWStorageBufferAttribute
```

### bufferType

```swift title="Declaration"
@objc public var bufferType: String
```

### bufferCount

```swift title="Declaration"
@objc public var bufferCount: Int
```

### isAtomic

```swift title="Declaration"
@objc public var isAtomic: Bool
```

### isStorageBufferNode

```swift title="Declaration"
@objc public var isStorageBufferNode: Bool
```

## Methods

### toAtomic

```swift title="Declaration"
@objc public func toAtomic() -> TSWStorageBufferNode
```

### toReadOnly

```swift title="Declaration"
@objc public func toReadOnly() -> TSWStorageBufferNode
```

### element

```swift title="Declaration"
@objc public func element(index: Int) -> TSWStorageArrayElementNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

