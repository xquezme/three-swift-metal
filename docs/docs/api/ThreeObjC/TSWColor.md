---
title: "TSWColor"
sidebar_label: "TSWColor"
description: "Public class TSWColor in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColor: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(hex: Int)
```

### init (3)

```swift title="Declaration"
@objc public init(red: CGFloat, green: CGFloat, blue: CGFloat)
```

## Properties

### r

```swift title="Declaration"
@objc public var r: CGFloat
```

### g

```swift title="Declaration"
@objc public var g: CGFloat
```

### b

```swift title="Declaration"
@objc public var b: CGFloat
```

## Methods

### setHex

```swift title="Declaration"
@objc(setHex:) public func setHex(_ hex: Int)
```

### getHex

```swift title="Declaration"
@objc public func getHex() -> Int
```

### getHexString

```swift title="Declaration"
@objc public func getHexString() -> String
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWColor
```

### copy

```swift title="Declaration"
@objc public func copy(_ other: TSWColor) -> TSWColor
```

### setRGB

```swift title="Declaration"
@objc(setRGBRed:green:blue:) public func setRGB(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat)
```

### multiplyScalar

```swift title="Declaration"
@objc public func multiplyScalar(_ scalar: CGFloat) -> TSWColor
```

### lerpColors

```swift title="Declaration"
@objc(lerpColors:toColor:alpha:) public func lerpColors(_ a: TSWColor, _ b: TSWColor, _ alpha: CGFloat)
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

