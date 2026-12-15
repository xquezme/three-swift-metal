---
title: "TSWOctree"
sidebar_label: "TSWOctree"
description: "Public class TSWOctree in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOctree: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithBox:) public init(box: TSWBox3?)
```

## Properties

### bounds

```swift title="Declaration"
@objc public var bounds: TSWBox3
```

### trianglesPerLeaf

```swift title="Declaration"
@objc public var trianglesPerLeaf: Int
```

### maxLevel

```swift title="Declaration"
@objc public var maxLevel: Int
```

### triangleCount

```swift title="Declaration"
@objc public var triangleCount: Int
```

## Methods

### addTriangle

```swift title="Declaration"
@objc(addTriangle:) public func addTriangle(_ triangle: TSWTriangle) -> TSWOctree
```

### build

```swift title="Declaration"
@objc public func build() -> TSWOctree
```

### rayIntersect

```swift title="Declaration"
@objc(rayIntersect:) public func rayIntersect(_ ray: TSWRay) -> TSWOctreeRayResult?
```

### boxIntersect

```swift title="Declaration"
@objc(boxIntersect:) public func boxIntersect(_ box: TSWBox3) -> TSWOctreeCollision?
```

### sphereIntersect

```swift title="Declaration"
@objc(sphereIntersect:) public func sphereIntersect(_ sphere: TSWSphere) -> TSWOctreeCollision?
```

### fromGraphNode

```swift title="Declaration"
@objc(fromGraphNode:) public func fromGraphNode(_ group: TSWObject3D) -> TSWOctree
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

