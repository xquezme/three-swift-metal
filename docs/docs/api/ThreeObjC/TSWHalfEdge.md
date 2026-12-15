---
title: "TSWHalfEdge"
sidebar_label: "TSWHalfEdge"
description: "Public class TSWHalfEdge in ThreeObjC."
---

```swift title="Declaration"
public final class TSWHalfEdge: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithVertex:face:) public init(vertex: TSWVertexNode, face: TSWFace)
```

## Properties

### vertex

```swift title="Declaration"
@objc public var vertex: TSWVertexNode
```

### face

```swift title="Declaration"
@objc public var face: TSWFace
```

### prev

```swift title="Declaration"
@objc public var prev: TSWHalfEdge?
```

### next

```swift title="Declaration"
@objc public var next: TSWHalfEdge?
```

### twin

```swift title="Declaration"
@objc public var twin: TSWHalfEdge?
```

## Methods

### head

```swift title="Declaration"
@objc public func head() -> TSWVertexNode
```

### tail

```swift title="Declaration"
@objc public func tail() -> TSWVertexNode?
```

### length

```swift title="Declaration"
@objc public func length() -> CGFloat
```

### lengthSquared

```swift title="Declaration"
@objc public func lengthSquared() -> CGFloat
```

### setTwin

```swift title="Declaration"
@objc(setTwin:) public func setTwin(_ edge: TSWHalfEdge)
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

