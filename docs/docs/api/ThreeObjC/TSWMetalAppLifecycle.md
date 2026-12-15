---
title: "TSWMetalAppLifecycle"
sidebar_label: "TSWMetalAppLifecycle"
description: "Public class TSWMetalAppLifecycle in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMetalAppLifecycle: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(center: NotificationCenter)
```

### init (3)

```swift title="Declaration"
public init(center: NotificationCenter, traitsProvider: (() -> TSWMetalDisplayTraits)?)
```

## Properties

### stateActive

```swift title="Declaration"
@objc public static let stateActive: Int = 0
```

### stateInactive

```swift title="Declaration"
@objc public static let stateInactive: Int = 1
```

### stateBackground

```swift title="Declaration"
@objc public static let stateBackground: Int = 2
```

### stateTerminated

```swift title="Declaration"
@objc public static let stateTerminated: Int = 3
```

### eventStateChanged

```swift title="Declaration"
@objc public static let eventStateChanged: Int = 0
```

### eventMemoryWarning

```swift title="Declaration"
@objc public static let eventMemoryWarning: Int = 1
```

### eventDisplayConfigurationChanged

```swift title="Declaration"
@objc public static let eventDisplayConfigurationChanged: Int = 2
```

### eventReduceMotionChanged

```swift title="Declaration"
@objc public static let eventReduceMotionChanged: Int = 3
```

### state

```swift title="Declaration"
@objc public var state: Int
```

### isActive

```swift title="Declaration"
@objc public var isActive: Bool
```

### isReduceMotionEnabled

```swift title="Declaration"
@objc public var isReduceMotionEnabled: Bool
```

## Methods

### observeEvents

```swift title="Declaration"
public func observeEvents(_ handler: @escaping (Int, Int) -> Void)
```

### stop

```swift title="Declaration"
@objc public func stop()
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

