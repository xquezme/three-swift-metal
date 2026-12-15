---
title: "TSWStorageBufferAttribute"
sidebar_label: "TSWStorageBufferAttribute"
description: "Objective-C facade for StorageBufferAttribute."
---

```swift title="Declaration"
@MainActor @objc(TSWStorageBufferAttribute) public final class TSWStorageBufferAttribute: NSObject
```

Objective-C facade for StorageBufferAttribute.

## Initializers

### init

```swift title="Declaration"
public init(_ attribute: StorageBufferAttribute)
```

### init (2)

```swift title="Declaration"
@objc public init(count: Int, itemSize: Int)
```

## Properties

### attribute

```swift title="Declaration"
public let attribute: StorageBufferAttribute
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### itemSize

```swift title="Declaration"
@objc public var itemSize: Int
```

### elementType

```swift title="Declaration"
@objc public var elementType: String
```

### byteStride

```swift title="Declaration"
@objc public var byteStride: Int
```

### version

```swift title="Declaration"
@objc public var version: Int
```

## Methods

### uint32Values

```swift title="Declaration"
@objc public func uint32Values() -> [UInt32]
```

### int32Values

```swift title="Declaration"
@objc public func int32Values() -> [Int32]
```

### float32Values

```swift title="Declaration"
@objc public func float32Values() -> [CGFloat]
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

