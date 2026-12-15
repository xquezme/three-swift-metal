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

#### Initializers

##### init

```swift title="Declaration"
public init(unpackColorSpace: ColorSpace)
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

#### Initializers

##### init

```swift title="Declaration"
public init(drawingBufferColorSpace: ColorSpace, toneMappingMode: String = "standard")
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

## Initializers

### init

```swift title="Declaration"
public init(
    primaries: [Float],
    whitePoint: [Float],
    transfer: ColorTransfer,
    toXYZ: Matrix3,
    fromXYZ: Matrix3,
    luminanceCoefficients: [Float],
    workingColorSpaceConfig: WorkingColorSpaceConfig? = nil,
    outputColorSpaceConfig: OutputColorSpaceConfig? = nil
)
```

## Properties

### primaries

```swift title="Declaration"
public var primaries: [Float]
```

### whitePoint

```swift title="Declaration"
public var whitePoint: [Float]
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
public var luminanceCoefficients: [Float]
```

### workingColorSpaceConfig

```swift title="Declaration"
public var workingColorSpaceConfig: WorkingColorSpaceConfig?
```

### outputColorSpaceConfig

```swift title="Declaration"
public var outputColorSpaceConfig: OutputColorSpaceConfig?
```

Defined in `Sources/ThreeMath/ColorSpace.swift` and module `ThreeMath`.

