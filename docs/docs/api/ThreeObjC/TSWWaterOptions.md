---
title: "TSWWaterOptions"
sidebar_label: "TSWWaterOptions"
description: "Public class TSWWaterOptions in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWaterOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### textureWidth

```swift title="Declaration"
@objc public var textureWidth: Int = 512
```

### textureHeight

```swift title="Declaration"
@objc public var textureHeight: Int = 512
```

### clipBias

```swift title="Declaration"
@objc public var clipBias: CGFloat = 0
```

### alpha

```swift title="Declaration"
@objc public var alpha: CGFloat = 1
```

### time

```swift title="Declaration"
@objc public var time: CGFloat = 0
```

### sunDirection

```swift title="Declaration"
@objc public var sunDirection: TSWVector3 = TSWVector3(x: 0.70707, y: 0.70707, z: 0)
```

### sunColor

```swift title="Declaration"
@objc public var sunColor: TSWColor = TSWColor(hex: 0xffffff)
```

### waterColor

```swift title="Declaration"
@objc public var waterColor: TSWColor = TSWColor(hex: 0x7F7F7F)
```

### distortionScale

```swift title="Declaration"
@objc public var distortionScale: CGFloat = 20
```

Defined in `Sources/ThreeObjC/Render/TSWWater.swift` and module `ThreeObjC`.

