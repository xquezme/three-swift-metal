---
title: "TSWFace"
sidebar_label: "TSWFace"
description: "Public class TSWFace in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFace: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### normal

```swift title="Declaration"
@objc public var normal: TSWVector3
```

### midpoint

```swift title="Declaration"
@objc public var midpoint: TSWVector3
```

### area

```swift title="Declaration"
@objc public var area: CGFloat
```

### constant

```swift title="Declaration"
@objc public var constant: CGFloat
```

### mark

```swift title="Declaration"
@objc public var mark: Int
```

### edge

```swift title="Declaration"
@objc public var edge: TSWHalfEdge?
```

## Methods

### create

```swift title="Declaration"
@objc(createWithA:b:c:) public static func create(
    _ a: TSWVertexNode,
    _ b: TSWVertexNode,
    _ c: TSWVertexNode,
) -> TSWFace
```

### getEdge

```swift title="Declaration"
@objc(getEdge:) public func getEdge(_ i: Int) -> TSWHalfEdge?
```

### compute

```swift title="Declaration"
@objc public func compute() -> TSWFace
```

### distanceToPoint

```swift title="Declaration"
@objc(distanceToPoint:) public func distanceToPoint(_ point: TSWVector3) -> CGFloat
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

