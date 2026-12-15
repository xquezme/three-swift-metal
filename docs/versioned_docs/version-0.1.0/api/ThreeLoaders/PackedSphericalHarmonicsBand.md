---
title: "PackedSphericalHarmonicsBand"
sidebar_label: "PackedSphericalHarmonicsBand"
description: "Packed high-order spherical harmonics coefficients for Gaussian splats."
---

```swift title="Declaration"
public struct PackedSphericalHarmonicsBand: Sendable, Equatable
```

Packed high-order spherical harmonics coefficients for Gaussian splats.

```js
const band = GaussianSplatUtils.createPackedSphericalHarmonicsBand( count, 1 );
```

```swift
let band = GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, 1)
```

## Initializers

### init

```swift title="Declaration"
public init(packed: [UInt32], bytes: [UInt8])
```

## Properties

### packed

```swift title="Declaration"
public var packed: [UInt32]
```

Packed 32-bit words containing four clamped-byte coefficients each.

### bytes

```swift title="Declaration"
public var bytes: [UInt8]
```

Byte view of the packed words.

Defined in `Sources/ThreeLoaders/GaussianSplatUtils.swift` and module `ThreeLoaders`.

