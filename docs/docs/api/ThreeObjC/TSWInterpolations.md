---
title: "TSWInterpolations"
sidebar_label: "TSWInterpolations"
description: "Public class TSWInterpolations in ThreeObjC."
---

```swift title="Declaration"
public final class TSWInterpolations: NSObject
```

## Methods

### catmullRom

```swift title="Declaration"
public static func catmullRom(
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
    _ p3: CGFloat,
) -> CGFloat
```

### quadraticBezier

```swift title="Declaration"
public static func quadraticBezier(
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
) -> CGFloat
```

### cubicBezier

```swift title="Declaration"
public static func cubicBezier(
    _ t: CGFloat,
    _ p0: CGFloat,
    _ p1: CGFloat,
    _ p2: CGFloat,
    _ p3: CGFloat,
) -> CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWCurveFacades.swift` and module `ThreeObjC`.

