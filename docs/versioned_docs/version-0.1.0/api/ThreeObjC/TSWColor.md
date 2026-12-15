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
@objc public init(red: Float, green: Float, blue: Float)
```

## Properties

### r

```swift title="Declaration"
@objc public var r: Float
```

### g

```swift title="Declaration"
@objc public var g: Float
```

### b

```swift title="Declaration"
@objc public var b: Float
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
@objc(setRGBRed:green:blue:) public func setRGB(_ r: Float, _ g: Float, _ b: Float)
```

### multiplyScalar

```swift title="Declaration"
@objc public func multiplyScalar(_ scalar: Float) -> TSWColor
```

### lerpColors

```swift title="Declaration"
@objc(lerpColors:toColor:alpha:) public func lerpColors(_ a: TSWColor, _ b: TSWColor, _ alpha: Float)
```

Defined in `Sources/ThreeObjC/TSWMath.swift` and module `ThreeObjC`.

