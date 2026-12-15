---
title: "TSWLoopNode"
sidebar_label: "TSWLoopNode"
description: "Public class TSWLoopNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLoopNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(count: Int, name: String, body: @escaping (TSWNode, TSWNodeBuilder) -> Void)
```

### init (2)

```swift title="Declaration"
public convenience init(count: Int, body: @escaping (TSWNode, TSWNodeBuilder) -> Void)
```

### init (3)

```swift title="Declaration"
public init(
    start: Int,
    end: Int,
    name: String,
    condition: String,
    body: @escaping (TSWNode, TSWNodeBuilder) -> Void,
)
```

### init (4)

```swift title="Declaration"
public init(
    startNode: TSWNode?,
    endNode: TSWNode?,
    name: String,
    condition: String,
    body: @escaping (TSWNode, TSWNodeBuilder) -> Void,
)
```

### init (5)

```swift title="Declaration"
public init(whileCondition: TSWNode, body: @escaping (TSWNodeBuilder) -> Void)
```

## Properties

### indexName

```swift title="Declaration"
@objc public var indexName: String
```

### startNode

```swift title="Declaration"
@objc public var startNode: TSWNode?
```

### endNode

```swift title="Declaration"
@objc public var endNode: TSWNode?
```

### condition

```swift title="Declaration"
@objc public var condition: String
```

### whileCondition

```swift title="Declaration"
@objc public var whileCondition: TSWNode?
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

