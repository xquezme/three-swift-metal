---
title: "TSWColorSpaceDefinition"
sidebar_label: "TSWColorSpaceDefinition"
description: "Public class TSWColorSpaceDefinition in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColorSpaceDefinition: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    primaries: [CGFloat],
    whitePoint: [CGFloat],
    transfer: TSWColorTransfer,
    toXYZ: TSWMatrix3,
    fromXYZ: TSWMatrix3,
    luminanceCoefficients: [CGFloat],
)
```

## Properties

### primaries

```swift title="Declaration"
@objc public var primaries: [CGFloat]
```

### whitePoint

```swift title="Declaration"
@objc public var whitePoint: [CGFloat]
```

### transfer

```swift title="Declaration"
@objc public var transfer: TSWColorTransfer
```

### toXYZ

```swift title="Declaration"
@objc public var toXYZ: TSWMatrix3
```

### fromXYZ

```swift title="Declaration"
@objc public var fromXYZ: TSWMatrix3
```

### luminanceCoefficients

```swift title="Declaration"
@objc public var luminanceCoefficients: [CGFloat]
```

### hasWorkingColorSpaceConfig

```swift title="Declaration"
@objc public var hasWorkingColorSpaceConfig: Bool
```

### workingColorSpaceUnpackColorSpace

```swift title="Declaration"
@objc public var workingColorSpaceUnpackColorSpace: TSWColorSpace?
```

### hasOutputColorSpaceConfig

```swift title="Declaration"
@objc public var hasOutputColorSpaceConfig: Bool
```

### outputDrawingBufferColorSpace

```swift title="Declaration"
@objc public var outputDrawingBufferColorSpace: TSWColorSpace?
```

### outputToneMappingMode

```swift title="Declaration"
@objc public var outputToneMappingMode: String?
```

### displayP3

```swift title="Declaration"
@objc public static var displayP3: TSWColorSpaceDefinition
```

### linearDisplayP3

```swift title="Declaration"
@objc public static var linearDisplayP3: TSWColorSpaceDefinition
```

### linearRec2020

```swift title="Declaration"
@objc public static var linearRec2020: TSWColorSpaceDefinition
```

### extendedSRGB

```swift title="Declaration"
@objc public static var extendedSRGB: TSWColorSpaceDefinition
```

## Methods

### setWorkingColorSpaceConfig

```swift title="Declaration"
public func setWorkingColorSpaceConfig(unpackColorSpace: TSWColorSpace)
```

### clearWorkingColorSpaceConfig

```swift title="Declaration"
@objc public func clearWorkingColorSpaceConfig()
```

### setOutputColorSpaceConfig

```swift title="Declaration"
public func setOutputColorSpaceConfig(drawingBufferColorSpace: TSWColorSpace, toneMappingMode: String)
```

### clearOutputColorSpaceConfig

```swift title="Declaration"
@objc public func clearOutputColorSpaceConfig()
```

### equals

```swift title="Declaration"
public func equals(_ other: TSWColorSpaceDefinition) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

