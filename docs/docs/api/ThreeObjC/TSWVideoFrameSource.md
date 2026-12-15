---
title: "TSWVideoFrameSource"
sidebar_label: "TSWVideoFrameSource"
description: "Public class TSWVideoFrameSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVideoFrameSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(output: AVPlayerItemVideoOutput?)
```

## Properties

### output

```swift title="Declaration"
@objc public var output: AVPlayerItemVideoOutput?
```

### pixelBuffer

```swift title="Declaration"
@objc public var pixelBuffer: CVPixelBuffer?
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

## Methods

### setFrame

```swift title="Declaration"
public func setFrame(_ pixelBuffer: CVPixelBuffer?)
```

### hasNewPixelBuffer

```swift title="Declaration"
public func hasNewPixelBuffer(forItemTime itemTime: CMTime) -> Bool
```

### copyPixelBuffer

```swift title="Declaration"
public func copyPixelBuffer(forItemTime itemTime: CMTime) -> CVPixelBuffer?
```

### update

```swift title="Declaration"
public func update(at itemTime: CMTime) -> Bool
```

Defined in `Sources/ThreeObjC/Materials/TSWTextureControlsFacades.swift` and module `ThreeObjC`.

