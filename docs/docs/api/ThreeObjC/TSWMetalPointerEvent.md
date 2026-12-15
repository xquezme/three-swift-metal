---
title: "TSWMetalPointerEvent"
sidebar_label: "TSWMetalPointerEvent"
description: "Public class TSWMetalPointerEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalPointerEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    phase: Int,
    location: TSWMetalPoint,
    pixelLocation: TSWMetalPoint,
    button: TSWMetalPointerButton,
    modifiers: TSWMetalModifiers,
    timestamp: Double,
    pointerId: Int,
    pressure: Double,
)
```

### init (3)

```swift title="Declaration"
public convenience init(phase: Int, location: TSWMetalPoint, pixelLocation: TSWMetalPoint)
```

## Properties

### phaseBegan

```swift title="Declaration"
@objc public static let phaseBegan: Int = 0
```

### phaseMoved

```swift title="Declaration"
@objc public static let phaseMoved: Int = 1
```

### phaseEnded

```swift title="Declaration"
@objc public static let phaseEnded: Int = 2
```

### phaseCancelled

```swift title="Declaration"
@objc public static let phaseCancelled: Int = 3
```

### phaseHover

```swift title="Declaration"
@objc public static let phaseHover: Int = 4
```

### phase

```swift title="Declaration"
@objc public var phase: Int
```

### location

```swift title="Declaration"
@objc public var location: TSWMetalPoint
```

### pixelLocation

```swift title="Declaration"
@objc public var pixelLocation: TSWMetalPoint
```

### button

```swift title="Declaration"
@objc public var button: TSWMetalPointerButton
```

### modifiers

```swift title="Declaration"
@objc public var modifiers: TSWMetalModifiers
```

### timestamp

```swift title="Declaration"
@objc public var timestamp: Double
```

### pointerId

```swift title="Declaration"
@objc public var pointerId: Int
```

### pressure

```swift title="Declaration"
@objc public var pressure: Double
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

