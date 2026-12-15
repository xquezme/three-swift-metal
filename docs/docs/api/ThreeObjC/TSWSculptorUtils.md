---
title: "TSWSculptorUtils"
sidebar_label: "TSWSculptorUtils"
description: "Public class TSWSculptorUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSculptorUtils: NSObject
```

## Properties

### TRI_INDEX

```swift title="Declaration"
@objc public static var TRI_INDEX: UInt32
```

### MAX_FLAG

```swift title="Declaration"
@objc public static var MAX_FLAG: Int32
```

## Methods

### triangleInsideSphere

```swift title="Declaration"
public static func triangleInsideSphere(
    _ point: TSWVector3,
    radiusSquared: CGFloat,
    v1: TSWVector3,
    v2: TSWVector3,
    v3: TSWVector3,
) -> Bool
```

### falloff

```swift title="Declaration"
@objc public static func falloff(_ dist: CGFloat) -> CGFloat
```

### tidy

```swift title="Declaration"
public static func tidy(_ array: [NSNumber]) -> [NSNumber]
```

### getMemory

```swift title="Declaration"
@objc public static func getMemory(_ byteLength: Int) -> Int
```

Defined in `Sources/ThreeObjC/Render/TSWWater2Bridges.swift` and module `ThreeObjC`.

