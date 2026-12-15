---
title: "TSWMetalKeyEvent"
sidebar_label: "TSWMetalKeyEvent"
description: "Public class TSWMetalKeyEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalKeyEvent: NSObject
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
    keyCode: Int,
    characters: String,
    isRepeat: Bool,
    modifiers: TSWMetalModifiers,
    timestamp: Double,
)
```

## Properties

### phaseDown

```swift title="Declaration"
@objc public static let phaseDown: Int = 0
```

### phaseUp

```swift title="Declaration"
@objc public static let phaseUp: Int = 1
```

### phase

```swift title="Declaration"
@objc public var phase: Int
```

### keyCode

```swift title="Declaration"
@objc public var keyCode: Int
```

### characters

```swift title="Declaration"
@objc public var characters: String
```

### isRepeat

```swift title="Declaration"
@objc public var isRepeat: Bool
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

