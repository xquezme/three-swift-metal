---
title: "TSWGeometryUtils"
sidebar_label: "TSWGeometryUtils"
description: "Public class TSWGeometryUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGeometryUtils: NSObject
```

## Methods

### hilbert2D

```swift title="Declaration"
@objc(hilbert2DWithCenter:size:iterations:) public static func hilbert2D(
    center: TSWVector3,
    size: CGFloat,
    iterations: Int,
) -> [TSWVector3]
```

### hilbert3D

```swift title="Declaration"
@objc(hilbert3DWithCenter:size:iterations:) public static func hilbert3D(
    center: TSWVector3,
    size: CGFloat,
    iterations: Int,
) -> [TSWVector3]
```

### gosper

```swift title="Declaration"
@objc(gosperSize:) public static func gosper(size: CGFloat) -> [CGFloat]
```

Defined in `Sources/ThreeObjC/Core/TSWInterpolantsAndCore.swift` and module `ThreeObjC`.

