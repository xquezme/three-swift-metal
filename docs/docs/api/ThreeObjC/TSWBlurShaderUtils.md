---
title: "TSWBlurShaderUtils"
sidebar_label: "TSWBlurShaderUtils"
description: "Public class TSWBlurShaderUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBlurShaderUtils: NSObject
```

## Methods

### createSampleWeights

```swift title="Declaration"
public static func createSampleWeights(_ kernelRadius: Int, _ stdDev: CGFloat) -> [CGFloat]
```

### createSampleOffsets

```swift title="Declaration"
public static func createSampleOffsets(_ kernelRadius: Int, _ uvIncrement: TSWVector2) -> [TSWVector2]
```

### configure

```swift title="Declaration"
public static func configure(
    _ pass: TSWShaderPass,
    kernelRadius: Int,
    stdDev: CGFloat,
    uvIncrement: TSWVector2,
)
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

