---
title: "TSWMeshletGeometryData"
sidebar_label: "TSWMeshletGeometryData"
description: "Public class TSWMeshletGeometryData in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMeshletGeometryData: NSObject
```

## Properties

### chunkCount

```swift title="Declaration"
@objc public var chunkCount: Int
```

### stride

```swift title="Declaration"
@objc public var stride: Int
```

### vertexCount

```swift title="Declaration"
@objc public var vertexCount: Int
```

### indexCount

```swift title="Declaration"
@objc public var indexCount: Int
```

### lodCount

```swift title="Declaration"
@objc public var lodCount: Int
```

### layoutKey

```swift title="Declaration"
@objc public var layoutKey: String
```

### chunkArray

```swift title="Declaration"
@objc public var chunkArray: [CGFloat]
```

## Methods

### position

```swift title="Declaration"
@objc(positionAt:) public func position(_ vertex: Int) -> TSWVector3
```

### normal

```swift title="Declaration"
@objc(normalAt:) public func normal(_ vertex: Int) -> TSWVector3
```

### uv

```swift title="Declaration"
@objc(uvAt:) public func uv(_ vertex: Int) -> TSWVector2
```

### hasAttribute

```swift title="Declaration"
@objc(hasAttribute:) public func hasAttribute(_ name: String) -> Bool
```

Defined in `Sources/ThreeObjC/Geometry/TSWMeshletGeometryUtils.swift` and module `ThreeObjC`.

