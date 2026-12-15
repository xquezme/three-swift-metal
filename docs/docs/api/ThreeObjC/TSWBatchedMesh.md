---
title: "TSWBatchedMesh"
sidebar_label: "TSWBatchedMesh"
description: "Public class TSWBatchedMesh in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBatchedMesh: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    maxInstanceCount: Int,
    maxVertexCount: Int,
    maxIndexCount: Int,
    material: TSWMaterial,
)
```

### init (3)

```swift title="Declaration"
public init(maxInstanceCount: Int, maxVertexCount: Int, material: TSWMaterial)
```

### init (4)

```swift title="Declaration"
public init(
    maxInstanceCount: Int,
    maxVertexCount: Int,
    maxIndexCount: Int,
    materials: [TSWMaterial],
)
```

## Properties

### perObjectFrustumCulled

```swift title="Declaration"
@objc public var perObjectFrustumCulled: Bool
```

### sortObjects

```swift title="Declaration"
@objc public var sortObjects: Bool
```

### boundingBox

```swift title="Declaration"
@objc public var boundingBox: TSWBox3?
```

### boundingSphere

```swift title="Declaration"
@objc public var boundingSphere: TSWSphere?
```

### maxInstanceCount

```swift title="Declaration"
@objc public var maxInstanceCount: Int
```

### maxVertexCount

```swift title="Declaration"
@objc public var maxVertexCount: Int
```

### maxIndexCount

```swift title="Declaration"
@objc public var maxIndexCount: Int
```

### instanceCount

```swift title="Declaration"
@objc public var instanceCount: Int
```

### geometryCount

```swift title="Declaration"
@objc public var geometryCount: Int
```

### unusedVertexCount

```swift title="Declaration"
@objc public var unusedVertexCount: Int
```

### unusedIndexCount

```swift title="Declaration"
@objc public var unusedIndexCount: Int
```

### multiDrawCount

```swift title="Declaration"
@objc public var multiDrawCount: Int
```

### mergedDrawCount

```swift title="Declaration"
@objc public var mergedDrawCount: Int
```

### multiDrawBytesPerElement

```swift title="Declaration"
@objc public var multiDrawBytesPerElement: Int
```

### multiDrawStarts

```swift title="Declaration"
@objc public var multiDrawStarts: [Int]
```

### multiDrawCounts

```swift title="Declaration"
@objc public var multiDrawCounts: [Int]
```

### mergedDrawStarts

```swift title="Declaration"
@objc public var mergedDrawStarts: [Int]
```

### mergedDrawCounts

```swift title="Declaration"
@objc public var mergedDrawCounts: [Int]
```

### mergedDrawInstanceCounts

```swift title="Declaration"
@objc public var mergedDrawInstanceCounts: [Int]
```

### indirectInstanceIds

```swift title="Declaration"
@objc public var indirectInstanceIds: [Int]
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry
```

### material

```swift title="Declaration"
@objc public var material: TSWMaterial
```

## Methods

### setCustomSort

```swift title="Declaration"
public func setCustomSort(
    _ block: (([TSWBatchedMeshSortItem], TSWCamera) -> [TSWBatchedMeshSortItem])?
) -> TSWBatchedMesh
```

### validateInstanceId

```swift title="Declaration"
public func validateInstanceId(_ instanceId: Int) throws
```

### validateGeometryId

```swift title="Declaration"
public func validateGeometryId(_ geometryId: Int) throws
```

### computeBoundingBox

```swift title="Declaration"
@objc public func computeBoundingBox()
```

### computeBoundingSphere

```swift title="Declaration"
@objc public func computeBoundingSphere()
```

### addInstance

```swift title="Declaration"
public func addInstance(_ geometryId: Int) throws -> NSNumber
```

### addGeometry

```swift title="Declaration"
public func addGeometry(
    _ geometry: TSWGeometry,
    reservedVertexCount: Int,
    reservedIndexCount: Int,
) throws -> NSNumber
```

### addGeometry (2)

```swift title="Declaration"
public func addGeometry(_ geometry: TSWGeometry) throws -> NSNumber
```

### setGeometryAt

```swift title="Declaration"
public func setGeometryAt(_ geometryId: Int, _ geometry: TSWGeometry) throws -> NSNumber
```

### deleteGeometry

```swift title="Declaration"
public func deleteGeometry(_ geometryId: Int) -> TSWBatchedMesh
```

### deleteInstance

```swift title="Declaration"
public func deleteInstance(_ instanceId: Int) throws -> TSWBatchedMesh
```

### optimize

```swift title="Declaration"
@objc public func optimize() -> TSWBatchedMesh
```

### getBoundingBoxAt

```swift title="Declaration"
@objc(boundingBoxAt:) public func getBoundingBoxAt(_ geometryId: Int) -> TSWBox3?
```

### getBoundingSphereAt

```swift title="Declaration"
@objc(boundingSphereAt:) public func getBoundingSphereAt(_ geometryId: Int) -> TSWSphere?
```

### setMatrixAt

```swift title="Declaration"
public func setMatrixAt(_ instanceId: Int, _ matrix: TSWMatrix4) throws -> TSWBatchedMesh
```

### getMatrixAt

```swift title="Declaration"
public func getMatrixAt(_ instanceId: Int) throws -> TSWMatrix4
```

### setColorAt

```swift title="Declaration"
public func setColorAt(_ instanceId: Int, color: TSWColor) throws -> TSWBatchedMesh
```

### setColorAt (2)

```swift title="Declaration"
public func setColorAt(_ instanceId: Int, vector4: TSWVector4) throws -> TSWBatchedMesh
```

### getColorAt

```swift title="Declaration"
public func getColorAt(_ instanceId: Int) throws -> TSWColor
```

### getColorVectorAt

```swift title="Declaration"
public func getColorVectorAt(_ instanceId: Int) throws -> TSWVector4
```

### setVisibleAt

```swift title="Declaration"
public func setVisibleAt(_ instanceId: Int, _ visible: Bool) throws -> TSWBatchedMesh
```

### getVisibleAt

```swift title="Declaration"
public func getVisibleAt(_ instanceId: Int) throws -> NSNumber
```

### isVisibleAt

```swift title="Declaration"
public func isVisibleAt(_ instanceId: Int) throws -> NSNumber
```

### setGeometryIdAt

```swift title="Declaration"
public func setGeometryIdAt(_ instanceId: Int, _ geometryId: Int) throws -> TSWBatchedMesh
```

### getGeometryIdAt

```swift title="Declaration"
public func getGeometryIdAt(_ instanceId: Int) throws -> NSNumber
```

### getGeometryRangeAt

```swift title="Declaration"
public func getGeometryRangeAt(_ geometryId: Int) throws -> TSWBatchedMeshGeometryRange
```

### setInstanceCount

```swift title="Declaration"
public func setInstanceCount(_ maxInstanceCount: Int) throws
```

### setGeometrySize

```swift title="Declaration"
public func setGeometrySize(_ maxVertexCount: Int, _ maxIndexCount: Int) throws
```

### updateDrawParameters

```swift title="Declaration"
public func updateDrawParameters(
    _ camera: TSWCamera,
    geometry: TSWGeometry?,
    material: TSWMaterial?,
    drawFormat: Int,
) -> TSWBatchedMesh
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

