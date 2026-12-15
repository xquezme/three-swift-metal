---
title: "ColorManagement"
sidebar_label: "ColorManagement"
description: "Color-space configuration and conversion helpers."
---

```swift title="Declaration"
public enum ColorManagement: Sendable
```

Color-space configuration and conversion helpers.

```js
THREE.ColorManagement.enabled = true;
THREE.ColorManagement.workingToColorSpace( color, THREE.SRGBColorSpace );
```

```swift
ColorManagement.enabled = true
ColorManagement.workingToColorSpace(&color, SRGBColorSpace)
```

## Properties

### enabled

```swift title="Declaration"
public static var enabled: Bool
```

Whether color management is active.

### workingColorSpace

```swift title="Declaration"
public static var workingColorSpace: ColorSpace
```

The working color space used for color calculations.

### spaces

```swift title="Declaration"
public static var spaces: [ColorSpace: ColorSpaceDefinition]
```

The registered color space definitions.

## Methods

### convert

```swift title="Declaration"
public static func convert(
    _ color: inout Color,
    _ sourceColorSpace: ColorSpace,
    _ targetColorSpace: ColorSpace,
) -> Color
```

Converts a color from one color space to another.

### workingToColorSpace

```swift title="Declaration"
public static func workingToColorSpace(_ color: inout Color, _ targetColorSpace: ColorSpace) -> Color
```

Converts a color from the working color space to the target color space.

### colorSpaceToWorking

```swift title="Declaration"
public static func colorSpaceToWorking(_ color: inout Color, _ sourceColorSpace: ColorSpace) -> Color
```

Converts a color from the source color space into the working color space.

### getPrimaries

```swift title="Declaration"
public static func getPrimaries(_ colorSpace: ColorSpace) -> [CGFloat]
```

### getTransfer

```swift title="Declaration"
public static func getTransfer(_ colorSpace: ColorSpace) -> ColorTransfer
```

### getToneMappingMode

```swift title="Declaration"
public static func getToneMappingMode(_ colorSpace: ColorSpace) -> String
```

### getLuminanceCoefficients

```swift title="Declaration"
public static func getLuminanceCoefficients(
    _ target: inout Vector3,
    _ colorSpace: ColorSpace = ColorManagement.workingColorSpace,
) -> Vector3
```

### define

```swift title="Declaration"
public static func define(_ colorSpaces: [ColorSpace: ColorSpaceDefinition])
```

### _getMatrix

```swift title="Declaration"
public static func _getMatrix(
    _ targetMatrix: inout Matrix3,
    _ sourceColorSpace: ColorSpace,
    _ targetColorSpace: ColorSpace,
) -> Matrix3
```

### _getDrawingBufferColorSpace

```swift title="Declaration"
public static func _getDrawingBufferColorSpace(_ colorSpace: ColorSpace) -> ColorSpace
```

### _getUnpackColorSpace

```swift title="Declaration"
public static func _getUnpackColorSpace(_ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> ColorSpace
```

Defined in `Sources/ThreeMath/Math/ColorManagement.swift` and module `ThreeMath`.

