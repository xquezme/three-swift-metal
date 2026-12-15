---
title: "TSWWorldUVGenerator"
sidebar_label: "TSWWorldUVGenerator"
description: "Public class TSWWorldUVGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWorldUVGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### generateTopUV

```swift title="Declaration"
public func generateTopUV(
    _ geometry: TSWGeometry,
    _ vertices: [CGFloat],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
) -> [TSWVector2]
```

### generateSideWallUV

```swift title="Declaration"
public func generateSideWallUV(
    _ geometry: TSWGeometry,
    _ vertices: [CGFloat],
    _ indexA: Int,
    _ indexB: Int,
    _ indexC: Int,
    _ indexD: Int,
) -> [TSWVector2]
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometryFacades.swift` and module `ThreeObjC`.

