---
title: "TSWMeshletGeometryUtils"
sidebar_label: "TSWMeshletGeometryUtils"
description: "Public class TSWMeshletGeometryUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMeshletGeometryUtils: NSObject
```

## Properties

### meshletSize

```swift title="Declaration"
@objc public static var meshletSize: Int
```

### maxLods

```swift title="Declaration"
@objc public static var maxLods: Int
```

## Methods

### createMeshlets

```swift title="Declaration"
@objc(createMeshletsWithGeometry:group:error:) public static func createMeshlets(
    _ geometry: TSWGeometry,
    group: TSWGeometryGroup?,
) throws -> TSWMeshletGeometryData
```

Defined in `Sources/ThreeObjC/Geometry/TSWMeshletGeometryUtils.swift` and module `ThreeObjC`.

