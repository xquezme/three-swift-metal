---
title: "TSWIfNode"
sidebar_label: "TSWIfNode"
description: "Public class TSWIfNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWIfNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(conditionNode: TSWNode, body: @escaping (TSWNodeBuilder) -> Void)
```

### init (2)

```swift title="Declaration"
public init(
    conditionNode: TSWNode,
    body: @escaping (TSWNodeBuilder) -> Void,
    elseBody: @escaping (TSWNodeBuilder) -> Void,
)
```

## Properties

### conditionNode

```swift title="Declaration"
@objc public var conditionNode: TSWNode
```

## Methods

### elseDo

```swift title="Declaration"
@objc(elseDo:) public func elseDo(_ body: @escaping (TSWNodeBuilder) -> Void) -> TSWIfNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

