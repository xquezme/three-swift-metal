---
title: "TSWMetalScrollEvent"
sidebar_label: "TSWMetalScrollEvent"
description: "Public class TSWMetalScrollEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalScrollEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    location: TSWMetalPoint,
    pixelLocation: TSWMetalPoint,
    deltaX: Double,
    deltaY: Double,
    isPrecise: Bool,
    modifiers: TSWMetalModifiers,
    timestamp: Double,
)
```

### init (3)

```swift title="Declaration"
public convenience init(
    location: TSWMetalPoint,
    pixelLocation: TSWMetalPoint,
    deltaX: Double,
    deltaY: Double,
)
```

## Properties

### location

```swift title="Declaration"
@objc public var location: TSWMetalPoint
```

### pixelLocation

```swift title="Declaration"
@objc public var pixelLocation: TSWMetalPoint
```

### deltaX

```swift title="Declaration"
@objc public var deltaX: Double
```

### deltaY

```swift title="Declaration"
@objc public var deltaY: Double
```

### isPrecise

```swift title="Declaration"
@objc public var isPrecise: Bool
```

### modifiers

```swift title="Declaration"
@objc public var modifiers: TSWMetalModifiers
```

### timestamp

```swift title="Declaration"
@objc public var timestamp: Double
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

