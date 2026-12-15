---
title: "TSWSculptorMesh"
sidebar_label: "TSWSculptorMesh"
description: "Public class TSWSculptorMesh in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSculptorMesh: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### nbVertices

```swift title="Declaration"
@objc public var nbVertices: Int
```

### nbFaces

```swift title="Declaration"
@objc public var nbFaces: Int
```

### nbTriangles

```swift title="Declaration"
@objc public var nbTriangles: Int
```

### topologyVersion

```swift title="Declaration"
@objc public var topologyVersion: Int
```

## Methods

### initFromGeometry

```swift title="Declaration"
@objc(initFromGeometry:) public func initFromGeometry(_ geometry: TSWGeometry)
```

### vertices

```swift title="Declaration"
@objc public func vertices() -> [CGFloat]
```

### normals

```swift title="Declaration"
@objc public func normals() -> [CGFloat]
```

### markTopologyChanged

```swift title="Declaration"
@objc public func markTopologyChanged()
```

Defined in `Sources/ThreeObjC/Helpers/TSWSculptorMesh.swift` and module `ThreeObjC`.

