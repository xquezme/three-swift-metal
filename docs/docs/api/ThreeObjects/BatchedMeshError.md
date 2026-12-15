---
title: "BatchedMeshError"
sidebar_label: "BatchedMeshError"
description: "Errors thrown by BatchedMesh capacity and identifier validation."
---

```swift title="Declaration"
public enum BatchedMeshError: Swift.Error, Sendable, Equatable, LocalizedError
```

Errors thrown by `BatchedMesh` capacity and identifier validation.

```js
try {
  batchedMesh.addInstance( geometryId );
} catch ( error ) {
  console.error( error.message );
}
```

```swift
do {
    try batchedMesh.addInstance(geometryId)
} catch {
    print(error.localizedDescription)
}
```

## Enumeration Cases

### indexConsistency

```swift title="Declaration"
case indexConsistency
```

A geometry does not consistently use an index buffer.

### missingAttribute

```swift title="Declaration"
case missingAttribute(String)
```

A geometry is missing an attribute required by the batch.

### inconsistentAttribute

```swift title="Declaration"
case inconsistentAttribute(String)
```

A geometry attribute has a different item size or normalized flag.

### maximumItemCountReached

```swift title="Declaration"
case maximumItemCountReached
```

The maximum number of instances has been reached.

### maximumGeometryCountReached

```swift title="Declaration"
case maximumGeometryCountReached
```

The maximum geometry slot count has been reached.

### reservedSpaceExceedsBuffer

```swift title="Declaration"
case reservedSpaceExceedsBuffer
```

Reserving space would exceed the batch vertex or index capacity.

### reservedSpaceNotLargeEnough

```swift title="Declaration"
case reservedSpaceNotLargeEnough
```

The geometry does not fit the reserved batch space.

### invalidInstanceId

```swift title="Declaration"
case invalidInstanceId(Int)
```

The instance identifier is out of range or deleted.

### invalidGeometryId

```swift title="Declaration"
case invalidGeometryId(Int)
```

The geometry identifier is out of range or deleted.

### instanceIdsOutsideRange

```swift title="Declaration"
case instanceIdsOutsideRange(Int)
```

Instance identifiers outside the requested capacity are in use.

### geometryVerticesInUse

```swift title="Declaration"
case geometryVerticesInUse(Int)
```

Geometry vertex ranges outside the requested capacity are in use.

### geometryIndicesInUse

```swift title="Declaration"
case geometryIndicesInUse(Int)
```

Geometry index ranges outside the requested capacity are in use.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeObjects/Meshes/BatchedMesh.swift` and module `ThreeObjects`.

