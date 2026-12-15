---
title: "TSWAnimationAction"
sidebar_label: "TSWAnimationAction"
description: "Public class TSWAnimationAction in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationAction: NSObject
```

## Properties

### time

```swift title="Declaration"
@objc public var time: CGFloat
```

### timeScale

```swift title="Declaration"
@objc public var timeScale: CGFloat
```

### weight

```swift title="Declaration"
@objc public var weight: CGFloat
```

### repetitions

```swift title="Declaration"
@objc public var repetitions: CGFloat
```

### paused

```swift title="Declaration"
@objc public var paused: Bool
```

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### clampWhenFinished

```swift title="Declaration"
@objc public var clampWhenFinished: Bool
```

## Methods

### play

```swift title="Declaration"
@objc public func play()
```

### stop

```swift title="Declaration"
@objc public func stop()
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### isRunning

```swift title="Declaration"
@objc public func isRunning() -> Bool
```

### isScheduled

```swift title="Declaration"
@objc public func isScheduled() -> Bool
```

### fadeIn

```swift title="Declaration"
@objc(fadeInDuration:) public func fadeIn(_ duration: CGFloat)
```

### fadeOut

```swift title="Declaration"
@objc(fadeOutDuration:) public func fadeOut(_ duration: CGFloat)
```

### stopFading

```swift title="Declaration"
@objc public func stopFading()
```

### getEffectiveWeight

```swift title="Declaration"
@objc public func getEffectiveWeight() -> CGFloat
```

### getEffectiveTimeScale

```swift title="Declaration"
@objc public func getEffectiveTimeScale() -> CGFloat
```

### getClip

```swift title="Declaration"
@objc public func getClip() -> TSWAnimationClip
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimation.swift` and module `ThreeObjC`.

