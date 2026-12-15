---
title: "TSWWater2Options"
sidebar_label: "TSWWater2Options"
description: "Public class TSWWater2Options in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWater2Options: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### color

```swift title="Declaration"
@objc public var color: TSWColor = TSWColor(hex: 0xffffff)
```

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

### flowDirection

```swift title="Declaration"
@objc public var flowDirection: TSWVector2 = TSWVector2(x: 1, y: 0)
```

### flowSpeed

```swift title="Declaration"
@objc public var flowSpeed: CGFloat = 0.03
```

### reflectivity

```swift title="Declaration"
@objc public var reflectivity: CGFloat = 0.02
```

### scale

```swift title="Declaration"
@objc public var scale: CGFloat = 1
```

Defined in `Sources/ThreeObjC/Render/TSWWater2Bridges.swift` and module `ThreeObjC`.

