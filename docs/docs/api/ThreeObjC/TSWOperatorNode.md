---
title: "TSWOperatorNode"
sidebar_label: "TSWOperatorNode"
description: "Public class TSWOperatorNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOperatorNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(op: String, aNode: TSWNode, bNode: TSWNode?, extra: [TSWNode])
```

### init (2)

```swift title="Declaration"
public convenience init(op: String, aNode: TSWNode, bNode: TSWNode?)
```

## Properties

### op

```swift title="Declaration"
@objc public var op: String
```

### operands

```swift title="Declaration"
@objc public var operands: [TSWNode]
```

### isOperatorNode

```swift title="Declaration"
@objc public var isOperatorNode: Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

