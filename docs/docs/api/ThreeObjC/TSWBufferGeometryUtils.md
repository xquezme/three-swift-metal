---
title: "TSWBufferGeometryUtils"
sidebar_label: "TSWBufferGeometryUtils"
description: "Public class TSWBufferGeometryUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBufferGeometryUtils: NSObject
```

## Methods

### mergeGeometries

```swift title="Declaration"
public static func mergeGeometries(_ geometries: [TSWGeometry], useGroups: Bool) -> TSWGeometry?
```

### mergeVertices

```swift title="Declaration"
public static func mergeVertices(_ geometry: TSWGeometry, tolerance: CGFloat) -> TSWGeometry
```

### mergeGroups

```swift title="Declaration"
public static func mergeGroups(_ geometry: TSWGeometry) -> TSWGeometry
```

### estimateBytesUsed

```swift title="Declaration"
public static func estimateBytesUsed(_ geometry: TSWGeometry) -> Int
```

### toCreasedNormals

```swift title="Declaration"
public static func toCreasedNormals(_ geometry: TSWGeometry, creaseAngle: CGFloat) -> TSWGeometry
```

### toTrianglesDrawMode

```swift title="Declaration"
public static func toTrianglesDrawMode(_ geometry: TSWGeometry, drawMode: Int) -> TSWGeometry
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometry.swift` and module `ThreeObjC`.

