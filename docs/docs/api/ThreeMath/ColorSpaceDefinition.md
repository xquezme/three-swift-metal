---
title: "ColorSpaceDefinition"
sidebar_label: "ColorSpaceDefinition"
description: "The description of a registered color space."
---

```swift title="Declaration"
public struct ColorSpaceDefinition: Sendable, Equatable, Hashable
```

The description of a registered color space.

```js
THREE.ColorManagement.define( {
  custom: { primaries: [ 0.64, 0.33, 0.3, 0.6, 0.15, 0.06 ], whitePoint: [ 0.3127, 0.329 ], transfer: THREE.SRGBTransfer,
    toXYZ: new THREE.Matrix3(), fromXYZ: new THREE.Matrix3(), luminanceCoefficients: [ 0.2126, 0.7152, 0.0722 ] }
} );
```

```swift
ColorManagement.define([
    .custom("custom"): ColorSpaceDefinition(
        primaries: [0.64, 0.33, 0.3, 0.6, 0.15, 0.06],
        whitePoint: [0.3127, 0.329],
        transfer: SRGBTransfer,
        toXYZ: Matrix3(),
        fromXYZ: Matrix3(),
        luminanceCoefficients: [0.2126, 0.7152, 0.0722]
    )
])
```

## Nested Types

### WorkingColorSpaceConfig

```swift title="Declaration"
public struct WorkingColorSpaceConfig: Sendable, Equatable, Hashable
```

The unpack color space used when a texture in this space is decoded.

```js
const config = { unpackColorSpace: THREE.SRGBColorSpace };
```

```swift
let config = ColorSpaceDefinition.WorkingColorSpaceConfig(unpackColorSpace: SRGBColorSpace)
```

#### Properties

##### unpackColorSpace

```swift title="Declaration"
public var unpackColorSpace: ColorSpace
```

### OutputColorSpaceConfig

```swift title="Declaration"
public struct OutputColorSpaceConfig: Sendable, Equatable, Hashable
```

The drawing-buffer and tone-mapping settings for a color space.

```js
const config = { drawingBufferColorSpace: THREE.SRGBColorSpace, toneMappingMode: 'standard' };
```

```swift
let config = ColorSpaceDefinition.OutputColorSpaceConfig(drawingBufferColorSpace: SRGBColorSpace)
```

#### Properties

##### drawingBufferColorSpace

```swift title="Declaration"
public var drawingBufferColorSpace: ColorSpace
```

##### toneMappingMode

```swift title="Declaration"
public var toneMappingMode: String
```

## Properties

### primaries

```swift title="Declaration"
public var primaries: [CGFloat]
```

### whitePoint

```swift title="Declaration"
public var whitePoint: [CGFloat]
```

### transfer

```swift title="Declaration"
public var transfer: ColorTransfer
```

### toXYZ

```swift title="Declaration"
public var toXYZ: Matrix3
```

### fromXYZ

```swift title="Declaration"
public var fromXYZ: Matrix3
```

### luminanceCoefficients

```swift title="Declaration"
public var luminanceCoefficients: [CGFloat]
```

### workingColorSpaceConfig

```swift title="Declaration"
public var workingColorSpaceConfig: WorkingColorSpaceConfig?
```

### outputColorSpaceConfig

```swift title="Declaration"
public var outputColorSpaceConfig: OutputColorSpaceConfig?
```

Defined in `Sources/ThreeMath/Math/ColorSpace.swift` and module `ThreeMath`.

