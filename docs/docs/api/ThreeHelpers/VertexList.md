---
title: "VertexList"
sidebar_label: "VertexList"
description: "A doubly linked list of convex hull vertex nodes."
---

```swift title="Declaration"
public final class VertexList
```

A doubly linked list of convex hull vertex nodes.

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### head

```swift title="Declaration"
public var head: VertexNode?
```

### tail

```swift title="Declaration"
public var tail: VertexNode?
```

## Methods

### first

```swift title="Declaration"
public func first() -> VertexNode?
```

### last

```swift title="Declaration"
public func last() -> VertexNode?
```

### clear

```swift title="Declaration"
public func clear() -> VertexList
```

### insertBefore

```swift title="Declaration"
public func insertBefore(_ target: VertexNode, _ vertex: VertexNode) -> VertexList
```

### insertAfter

```swift title="Declaration"
public func insertAfter(_ target: VertexNode, _ vertex: VertexNode) -> VertexList
```

### append

```swift title="Declaration"
public func append(_ vertex: VertexNode) -> VertexList
```

### appendChain

```swift title="Declaration"
public func appendChain(_ vertex: VertexNode) -> VertexList
```

### remove

```swift title="Declaration"
public func remove(_ vertex: VertexNode) -> VertexList
```

### removeSubList

```swift title="Declaration"
public func removeSubList(_ a: VertexNode, _ b: VertexNode) -> VertexList
```

### isEmpty

```swift title="Declaration"
public func isEmpty() -> Bool
```

Returns whether the list is empty.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexHullTypes.swift` and module `ThreeHelpers`.

