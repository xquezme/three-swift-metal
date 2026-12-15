---
title: "TSWMetalDisplayTraits"
sidebar_label: "TSWMetalDisplayTraits"
description: "Public class TSWMetalDisplayTraits in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalDisplayTraits: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    pixelScale: Double,
    nativeScale: Double,
    maximumFramesPerSecond: Int,
    displayCount: Int,
    isReduceMotionEnabled: Bool,
    screenPixelSize: TSWMetalPoint,
    screenPointSize: TSWMetalPoint,
)
```

## Properties

### current

```swift title="Declaration"
@objc public static var current: TSWMetalDisplayTraits
```

### pixelScale

```swift title="Declaration"
@objc public var pixelScale: Double
```

### nativeScale

```swift title="Declaration"
@objc public var nativeScale: Double
```

### maximumFramesPerSecond

```swift title="Declaration"
@objc public var maximumFramesPerSecond: Int
```

### displayCount

```swift title="Declaration"
@objc public var displayCount: Int
```

### isReduceMotionEnabled

```swift title="Declaration"
@objc public var isReduceMotionEnabled: Bool
```

### screenPixelSize

```swift title="Declaration"
@objc public var screenPixelSize: TSWMetalPoint
```

### screenPointSize

```swift title="Declaration"
@objc public var screenPointSize: TSWMetalPoint
```

### isProMotion

```swift title="Declaration"
@objc public var isProMotion: Bool
```

### preferredFramesPerSecond

```swift title="Declaration"
@objc public var preferredFramesPerSecond: Int
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWMetalDisplayTraits) -> Bool
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

