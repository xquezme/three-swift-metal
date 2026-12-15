---
title: "TSWGaussianSplatUtils"
sidebar_label: "TSWGaussianSplatUtils"
description: "Public class TSWGaussianSplatUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGaussianSplatUtils: NSObject
```

## Properties

### shC0

```swift title="Declaration"
@objc public static var shC0: CGFloat
```

### shBandComponents

```swift title="Declaration"
@objc public static var shBandComponents: [Int]
```

### shBandWords

```swift title="Declaration"
@objc public static var shBandWords: [Int]
```

## Methods

### sigmoid

```swift title="Declaration"
@objc public static func sigmoid(_ value: CGFloat) -> CGFloat
```

### sh0ToLinear

```swift title="Declaration"
@objc public static func sh0ToLinear(_ coefficient: CGFloat) -> CGFloat
```

### linearToSH0

```swift title="Declaration"
@objc public static func linearToSH0(_ color: CGFloat) -> CGFloat
```

### writeColorBytes

```swift title="Declaration"
public static func writeColorBytes(
    _ target: [CGFloat],
    offset: Int,
    r: CGFloat,
    g: CGFloat,
    b: CGFloat,
    a: CGFloat,
) -> [CGFloat]
```

### writeColorBytesFromSH0

```swift title="Declaration"
public static func writeColorBytesFromSH0(
    _ target: [CGFloat],
    offset: Int,
    r: CGFloat,
    g: CGFloat,
    b: CGFloat,
    a: CGFloat,
) -> [CGFloat]
```

### writeCovariance

```swift title="Declaration"
public static func writeCovariance(
    _ target: [CGFloat],
    offset: Int,
    sx: CGFloat,
    sy: CGFloat,
    sz: CGFloat,
    qx: CGFloat,
    qy: CGFloat,
    qz: CGFloat,
    qw: CGFloat,
) -> [CGFloat]
```

### createPackedSphericalHarmonicsBand

```swift title="Declaration"
public static func createPackedSphericalHarmonicsBand(
    _ count: Int,
    _ degree: Int,
) -> TSWPackedSphericalHarmonicsBand
```

### createSphericalHarmonicsAttribute

```swift title="Declaration"
public static func createSphericalHarmonicsAttribute(
    _ values: [UInt32],
    count: Int,
    degree: Int,
) throws -> TSWBufferAttribute
```

### getSphericalHarmonicsDegree

```swift title="Declaration"
public static func getSphericalHarmonicsDegree(_ geometry: TSWBufferGeometry?) throws -> NSNumber
```

### createGaussianSplatGeometry

```swift title="Declaration"
public static func createGaussianSplatGeometry(
    centers: [CGFloat],
    covariances: [CGFloat],
    colors: [CGFloat],
    sphericalHarmonics: [String: Any],
) throws -> TSWBufferGeometry
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

