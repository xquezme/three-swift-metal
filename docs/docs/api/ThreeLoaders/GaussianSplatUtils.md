---
title: "GaussianSplatUtils"
sidebar_label: "GaussianSplatUtils"
description: "Shared helpers for decoding Gaussian splat geometry and covariance data."
---

```swift title="Declaration"
public enum GaussianSplatUtils
```

Shared helpers for decoding Gaussian splat geometry and covariance data.

```js
const geometry = GaussianSplatUtils.createGaussianSplatGeometry( centers, covariances, colors );
```

```swift
let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors)
```

## Properties

### SH_C0

```swift title="Declaration"
public static let SH_C0: CGFloat = 0.2820947917738781
```

The zero-order spherical harmonics constant.

### SH_BAND_COMPONENTS

```swift title="Declaration"
public static let SH_BAND_COMPONENTS: [Int] = [0, 9, 15, 21]
```

Number of higher-order spherical harmonics coefficients per band.

### SH_BAND_WORDS

```swift title="Declaration"
public static let SH_BAND_WORDS: [Int] = [0, 3, 4, 6]
```

Packed 32-bit word counts per spherical harmonics band.

## Methods

### sigmoid

```swift title="Declaration"
public static func sigmoid(_ value: CGFloat) -> CGFloat
```

Numerically stable logistic function.

### sh0ToLinear

```swift title="Declaration"
public static func sh0ToLinear(_ coefficient: CGFloat) -> CGFloat
```

Converts a zero-order spherical harmonics coefficient to linear color.

### linearToSH0

```swift title="Declaration"
public static func linearToSH0(_ color: CGFloat) -> CGFloat
```

Converts linear color to a zero-order spherical harmonics coefficient.

### writeColorBytes

```swift title="Declaration"
public static func writeColorBytes(
    _ target: inout [CGFloat],
    _ offset: Int,
    _ r: CGFloat,
    _ g: CGFloat,
    _ b: CGFloat,
    _ a: CGFloat,
)
```

Writes clamped RGBA color bytes into the target array.

### writeColorBytesFromSH0

```swift title="Declaration"
public static func writeColorBytesFromSH0(
    _ target: inout [CGFloat],
    _ offset: Int,
    _ r: CGFloat,
    _ g: CGFloat,
    _ b: CGFloat,
    _ a: CGFloat,
)
```

Writes RGBA color bytes from zero-order spherical harmonics coefficients.

### writeCovariance

```swift title="Declaration"
public static func writeCovariance(
    _ target: inout [CGFloat],
    _ offset: Int,
    _ sx: CGFloat,
    _ sy: CGFloat,
    _ sz: CGFloat,
    _ qx: CGFloat,
    _ qy: CGFloat,
    _ qz: CGFloat,
    _ qw: CGFloat,
)
```

Writes a symmetric 3×3 covariance matrix from scale and rotation components.

### createPackedSphericalHarmonicsBand

```swift title="Declaration"
public static func createPackedSphericalHarmonicsBand(
    _ count: Int,
    _ degree: Int,
) -> PackedSphericalHarmonicsBand
```

Creates a zero-filled packed spherical harmonics band.

### createSphericalHarmonicsAttribute

```swift title="Declaration"
public static func createSphericalHarmonicsAttribute(
    _ values: [UInt32],
    _ count: Int,
    _ degree: Int,
) throws -> BufferAttribute
```

Creates a packed uint32 buffer attribute for a spherical harmonics band.

### getSphericalHarmonicsDegree

```swift title="Declaration"
public static func getSphericalHarmonicsDegree(_ geometry: BufferGeometry?) throws -> Int
```

Returns the highest contiguous spherical harmonics band degree on a geometry.

### createGaussianSplatGeometry

```swift title="Declaration"
public static func createGaussianSplatGeometry(
    _ centers: [CGFloat],
    _ covariances: [CGFloat],
    _ colors: [CGFloat],
    _ sphericalHarmonics: [String: [UInt32]] = [:],
) throws -> BufferGeometry
```

Creates a geometry with position, covariance, normalized color, and optional spherical harmonics attributes.

Defined in `Sources/ThreeLoaders/Core/GaussianSplatUtils.swift` and module `ThreeLoaders`.

