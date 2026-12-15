---
title: "TSWMetalGestureEvent"
sidebar_label: "TSWMetalGestureEvent"
description: "Public class TSWMetalGestureEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalGestureEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    kind: TSWMetalGestureKind,
    value: Double,
    location: TSWMetalPoint,
    pixelLocation: TSWMetalPoint,
    isActive: Bool,
    timestamp: Double,
)
```

## Properties

### kind

```swift title="Declaration"
@objc public var kind: TSWMetalGestureKind
```

### value

```swift title="Declaration"
@objc public var value: Double
```

### location

```swift title="Declaration"
@objc public var location: TSWMetalPoint
```

### pixelLocation

```swift title="Declaration"
@objc public var pixelLocation: TSWMetalPoint
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

### timestamp

```swift title="Declaration"
@objc public var timestamp: Double
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

