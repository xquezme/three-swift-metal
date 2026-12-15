---
title: "TSWBarrierNode"
sidebar_label: "TSWBarrierNode"
description: "Objective-C facade for BarrierNode."
---

```swift title="Declaration"
@MainActor @objc(TSWBarrierNode) public final class TSWBarrierNode: NSObject
```

Objective-C facade for BarrierNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: BarrierNode)
```

### init (2)

```swift title="Declaration"
@objc public init(scope: String)
```

## Properties

### node

```swift title="Declaration"
public let node: BarrierNode
```

### scope

```swift title="Declaration"
@objc public var scope: String
```

### isBarrierNode

```swift title="Declaration"
@objc public var isBarrierNode: Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

