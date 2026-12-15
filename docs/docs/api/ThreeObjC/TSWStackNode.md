---
title: "TSWStackNode"
sidebar_label: "TSWStackNode"
description: "Public class TSWStackNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWStackNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(parent: TSWStackNode?)
```

### init (2)

```swift title="Declaration"
@objc public override init()
```

## Properties

### nodes

```swift title="Declaration"
@objc public var nodes: [TSWNode]
```

### outputNode

```swift title="Declaration"
@objc public var outputNode: TSWNode?
```

### parent

```swift title="Declaration"
@objc public var parent: TSWStackNode?
```

## Methods

### addToStack

```swift title="Declaration"
@objc(addToStack:) public func addToStack(_ node: TSWNode) -> TSWStackNode
```

### addToStack (2)

```swift title="Declaration"
@objc(addNodesToStack:) public func addToStack(_ nodes: [TSWNode]) -> TSWStackNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

