---
title: "TSWConvexHull"
sidebar_label: "TSWConvexHull"
description: "Public class TSWConvexHull in ThreeObjC."
---

```swift title="Declaration"
public final class TSWConvexHull: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### tolerance

```swift title="Declaration"
@objc public var tolerance: CGFloat
```

### faceCount

```swift title="Declaration"
@objc public var faceCount: Int
```

### vertexCount

```swift title="Declaration"
@objc public var vertexCount: Int
```

### faces

```swift title="Declaration"
@objc public var faces: [TSWFace]
```

### vertices

```swift title="Declaration"
@objc public var vertices: [TSWVertexNode]
```

## Methods

### setFromPoints

```swift title="Declaration"
@objc(setFromPoints:) @discardableResult public func setFromPoints(_ points: [TSWVector3]) -> TSWConvexHull
```

### setFromObject

```swift title="Declaration"
@objc(setFromObject:) @discardableResult public func setFromObject(_ object: TSWObject3D) -> TSWConvexHull
```

### containsPoint

```swift title="Declaration"
@objc(containsPoint:) public func containsPoint(_ point: TSWVector3) -> Bool
```

### intersectRay

```swift title="Declaration"
@objc(intersectRay:target:) public func intersectRay(_ ray: TSWRay, target: TSWVector3) -> TSWVector3?
```

### intersectsRay

```swift title="Declaration"
@objc(intersectsRay:) public func intersectsRay(_ ray: TSWRay) -> Bool
```

### makeEmpty

```swift title="Declaration"
@objc public func makeEmpty()
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHull.swift` and module `ThreeObjC`.

