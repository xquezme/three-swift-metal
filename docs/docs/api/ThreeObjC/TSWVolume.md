---
title: "TSWVolume"
sidebar_label: "TSWVolume"
description: "Public class TSWVolume in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVolume: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithXLength:yLength:zLength:type:data:) public init?(
    xLength: Int,
    yLength: Int,
    zLength: Int,
    type: String,
    data: [UInt8],
)
```

## Properties

### xLength

```swift title="Declaration"
@objc public var xLength: Int
```

### yLength

```swift title="Declaration"
@objc public var yLength: Int
```

### zLength

```swift title="Declaration"
@objc public var zLength: Int
```

### spacing

```swift title="Declaration"
@objc public var spacing: [CGFloat]
```

### offset

```swift title="Declaration"
@objc public var offset: [CGFloat]
```

### min

```swift title="Declaration"
@objc public var min: CGFloat
```

### max

```swift title="Declaration"
@objc public var max: CGFloat
```

### lowerThreshold

```swift title="Declaration"
@objc public var lowerThreshold: CGFloat
```

### upperThreshold

```swift title="Declaration"
@objc public var upperThreshold: CGFloat
```

## Methods

### getData

```swift title="Declaration"
@objc(getDataForI:j:k:) public func getData(_ i: Int, _ j: Int, _ k: Int) -> CGFloat
```

### map

```swift title="Declaration"
@objc(map:) public func map(_ transform: @escaping (CGFloat, Int) -> CGFloat) -> TSWVolume?
```

### computeMinMax

```swift title="Declaration"
@objc public func computeMinMax() -> [CGFloat]
```

### extractSlice

```swift title="Declaration"
@objc(extractSliceForAxis:index:) public func extractSlice(axis: String, index: Int) -> TSWVolumeSlice
```

### repaintAllSlices

```swift title="Declaration"
@objc public func repaintAllSlices()
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

