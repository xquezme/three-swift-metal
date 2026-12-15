---
title: "TSWAudio"
sidebar_label: "TSWAudio"
description: "Public class TSWAudio in ThreeObjC."
---

```swift title="Declaration"
public class TSWAudio: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### autoplay

```swift title="Declaration"
@objc public var autoplay: Bool
```

### detune

```swift title="Declaration"
@objc public var detune: Float
```

### loop

```swift title="Declaration"
@objc public var loop: Bool
```

### loopStart

```swift title="Declaration"
@objc public var loopStart: Float
```

### loopEnd

```swift title="Declaration"
@objc public var loopEnd: Float
```

### offset

```swift title="Declaration"
@objc public var offset: Float
```

### playbackRate

```swift title="Declaration"
@objc public var playbackRate: Float
```

### volume

```swift title="Declaration"
@objc public var volume: Float
```

### duration

```swift title="Declaration"
@objc public var duration: Float
```

## Methods

### play

```swift title="Declaration"
@objc public func play()
```

### pause

```swift title="Declaration"
@objc public func pause()
```

### stop

```swift title="Declaration"
@objc public func stop()
```

### getFilters

```swift title="Declaration"
@objc public func getFilters() -> [AnyObject]
```

### onEnded

```swift title="Declaration"
@objc public func onEnded()
```

Defined in `Sources/ThreeObjC/TSWAudio.swift` and module `ThreeObjC`.

