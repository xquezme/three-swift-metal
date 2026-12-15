---
title: "TSWVertexList"
sidebar_label: "TSWVertexList"
description: "Public class TSWVertexList in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVertexList: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### head

```swift title="Declaration"
@objc public var head: TSWVertexNode?
```

### tail

```swift title="Declaration"
@objc public var tail: TSWVertexNode?
```

### isEmpty

```swift title="Declaration"
@objc public var isEmpty: Bool
```

## Methods

### clear

```swift title="Declaration"
@objc public func clear()
```

### insertBefore

```swift title="Declaration"
@objc(insertBefore:vertex:) public func insertBefore(_ target: TSWVertexNode, _ vertex: TSWVertexNode)
```

### insertAfter

```swift title="Declaration"
@objc(insertAfter:vertex:) public func insertAfter(_ target: TSWVertexNode, _ vertex: TSWVertexNode)
```

### append

```swift title="Declaration"
@objc(append:) public func append(_ vertex: TSWVertexNode)
```

### remove

```swift title="Declaration"
@objc(remove:) public func remove(_ vertex: TSWVertexNode)
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

