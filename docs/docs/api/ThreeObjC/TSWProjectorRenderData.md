---
title: "TSWProjectorRenderData"
sidebar_label: "TSWProjectorRenderData"
description: "Public class TSWProjectorRenderData in ThreeObjC."
---

```swift title="Declaration"
public final class TSWProjectorRenderData: NSObject
```

## Properties

### objectCount

```swift title="Declaration"
@objc public var objectCount: Int
```

### lightCount

```swift title="Declaration"
@objc public var lightCount: Int
```

### elementCount

```swift title="Declaration"
@objc public var elementCount: Int
```

## Methods

### object

```swift title="Declaration"
@objc(objectAt:) public func object(at index: Int) -> TSWRenderableObject?
```

### element

```swift title="Declaration"
@objc(elementAt:) public func element(at index: Int) -> Any?
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

