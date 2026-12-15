---
title: "TSWVertexNode"
sidebar_label: "TSWVertexNode"
description: "Public class TSWVertexNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVertexNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### point

```swift title="Declaration"
@objc public var point: TSWVector3
```

### prev

```swift title="Declaration"
@objc public var prev: TSWVertexNode?
```

### next

```swift title="Declaration"
@objc public var next: TSWVertexNode?
```

### face

```swift title="Declaration"
@objc public var face: TSWFace?
```

## Methods

### setPoint

```swift title="Declaration"
@objc(setPointX:y:z:) public func setPoint(x: CGFloat, y: CGFloat, z: CGFloat)
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

