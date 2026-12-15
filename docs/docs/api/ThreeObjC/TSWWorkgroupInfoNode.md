---
title: "TSWWorkgroupInfoNode"
sidebar_label: "TSWWorkgroupInfoNode"
description: "Objective-C facade for WorkgroupInfoNode."
---

```swift title="Declaration"
@MainActor @objc(TSWWorkgroupInfoNode) public final class TSWWorkgroupInfoNode: NSObject
```

Objective-C facade for WorkgroupInfoNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: WorkgroupInfoNode)
```

### init (2)

```swift title="Declaration"
@objc public init(type: String, count: Int)
```

## Properties

### node

```swift title="Declaration"
public let node: WorkgroupInfoNode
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

### isWorkgroupInfoNode

```swift title="Declaration"
@objc public var isWorkgroupInfoNode: Bool
```

## Methods

### toAtomic

```swift title="Declaration"
@objc public func toAtomic() -> TSWWorkgroupInfoNode
```

### setName

```swift title="Declaration"
@objc public func setName(_ name: String) -> TSWWorkgroupInfoNode
```

### element

```swift title="Declaration"
@objc public func element(index: Int) -> TSWWorkgroupInfoElementNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

