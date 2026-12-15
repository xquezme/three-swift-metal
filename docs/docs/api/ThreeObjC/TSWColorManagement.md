---
title: "TSWColorManagement"
sidebar_label: "TSWColorManagement"
description: "Public class TSWColorManagement in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColorManagement: NSObject
```

## Properties

### enabled

```swift title="Declaration"
@objc public static var enabled: Bool
```

### workingColorSpace

```swift title="Declaration"
@objc public static var workingColorSpace: TSWColorSpace
```

### spaces

```swift title="Declaration"
@objc public static var spaces: [String: TSWColorSpaceDefinition]
```

## Methods

### convert

```swift title="Declaration"
public static func convert(
    _ color: TSWColor,
    sourceColorSpace: TSWColorSpace,
    targetColorSpace: TSWColorSpace,
) -> TSWColor
```

### workingToColorSpace

```swift title="Declaration"
public static func workingToColorSpace(_ color: TSWColor, targetColorSpace: TSWColorSpace) -> TSWColor
```

### colorSpaceToWorking

```swift title="Declaration"
public static func colorSpaceToWorking(_ color: TSWColor, sourceColorSpace: TSWColorSpace) -> TSWColor
```

### getPrimaries

```swift title="Declaration"
public static func getPrimaries(_ colorSpace: TSWColorSpace) -> [CGFloat]
```

### getTransfer

```swift title="Declaration"
public static func getTransfer(_ colorSpace: TSWColorSpace) -> TSWColorTransfer
```

### getToneMappingMode

```swift title="Declaration"
public static func getToneMappingMode(_ colorSpace: TSWColorSpace) -> String
```

### getLuminanceCoefficients

```swift title="Declaration"
public static func getLuminanceCoefficients(_ colorSpace: TSWColorSpace, target: TSWVector3) -> TSWVector3
```

### getLuminanceCoefficients (2)

```swift title="Declaration"
public static func getLuminanceCoefficients(_ target: TSWVector3) -> TSWVector3
```

### define

```swift title="Declaration"
public static func define(_ colorSpaces: [String: TSWColorSpaceDefinition])
```

### getMatrix

```swift title="Declaration"
public static func getMatrix(
    _ sourceColorSpace: TSWColorSpace,
    _ targetColorSpace: TSWColorSpace,
    target: TSWMatrix3,
) -> TSWMatrix3
```

### getDrawingBufferColorSpace

```swift title="Declaration"
public static func getDrawingBufferColorSpace(_ colorSpace: TSWColorSpace) -> TSWColorSpace
```

### getUnpackColorSpace

```swift title="Declaration"
@objc public static func getUnpackColorSpace() -> TSWColorSpace
```

### getUnpackColorSpace (2)

```swift title="Declaration"
public static func getUnpackColorSpace(_ colorSpace: TSWColorSpace) -> TSWColorSpace
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

