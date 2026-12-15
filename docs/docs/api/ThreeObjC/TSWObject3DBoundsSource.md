---
title: "TSWObject3DBoundsSource"
sidebar_label: "TSWObject3DBoundsSource"
description: "Public class TSWObject3DBoundsSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWObject3DBoundsSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(object: TSWObject3D)
```

## Properties

### matrixWorld

```swift title="Declaration"
@objc public var matrixWorld: TSWMatrix4
```

### boundsIsMesh

```swift title="Declaration"
@objc public var boundsIsMesh: Bool
```

### boundsIsInstancedMesh

```swift title="Declaration"
@objc public var boundsIsInstancedMesh: Bool
```

### boundsIsBatchedMesh

```swift title="Declaration"
@objc public var boundsIsBatchedMesh: Bool
```

### boundsBoundingBox

```swift title="Declaration"
@objc public var boundsBoundingBox: TSWBox3?
```

### boundsGeometryBoundingBox

```swift title="Declaration"
@objc public var boundsGeometryBoundingBox: TSWBox3?
```

### boundsBoundingSphere

```swift title="Declaration"
@objc public var boundsBoundingSphere: TSWSphere?
```

### boundsGeometryBoundingSphere

```swift title="Declaration"
@objc public var boundsGeometryBoundingSphere: TSWSphere?
```

### boundsPositionAttribute

```swift title="Declaration"
@objc public var boundsPositionAttribute: TSWBufferAttributeReadable?
```

### boundsChildren

```swift title="Declaration"
@objc public var boundsChildren: [TSWObject3DBoundsSource]
```

## Methods

### updateBoundsWorldMatrix

```swift title="Declaration"
public func updateBoundsWorldMatrix(_ updateParents: Bool, _ updateChildren: Bool)
```

### boundsVertexPosition

```swift title="Declaration"
public func boundsVertexPosition(_ index: Int, target: TSWVector3) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

