---
title: "TSWAnimationClip"
sidebar_label: "TSWAnimationClip"
description: "Public class TSWAnimationClip in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAnimationClip: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(name: String, duration: CGFloat)
```

### init (2)

```swift title="Declaration"
@objc public override convenience init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### duration

```swift title="Declaration"
@objc public var duration: CGFloat
```

### trackCount

```swift title="Declaration"
@objc public var trackCount: Int
```

## Methods

### addTrack

```swift title="Declaration"
@objc(addTrack:) public func addTrack(_ track: TSWKeyframeTrack)
```

### resetDuration

```swift title="Declaration"
@objc public func resetDuration()
```

### trim

```swift title="Declaration"
@objc public func trim()
```

### validate

```swift title="Declaration"
@objc public func validate() -> Bool
```

### optimize

```swift title="Declaration"
@objc public func optimize()
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWAnimationClip
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimation.swift` and module `ThreeObjC`.

