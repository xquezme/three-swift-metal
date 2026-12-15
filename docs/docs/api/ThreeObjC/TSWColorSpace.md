---
title: "TSWColorSpace"
sidebar_label: "TSWColorSpace"
description: "Public class TSWColorSpace in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColorSpace: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(rawValue: String)
```

## Properties

### rawValue

```swift title="Declaration"
@objc public var rawValue: String
```

### isNoColorSpace

```swift title="Declaration"
@objc public var isNoColorSpace: Bool
```

### isSRGB

```swift title="Declaration"
@objc public var isSRGB: Bool
```

### isLinearSRGB

```swift title="Declaration"
@objc public var isLinearSRGB: Bool
```

### noColorSpace

```swift title="Declaration"
@objc public static var noColorSpace: TSWColorSpace
```

### srgb

```swift title="Declaration"
@objc public static var srgb: TSWColorSpace
```

### srgbLinear

```swift title="Declaration"
@objc public static var srgbLinear: TSWColorSpace
```

### displayP3

```swift title="Declaration"
@objc public static var displayP3: TSWColorSpace
```

### linearDisplayP3

```swift title="Declaration"
@objc public static var linearDisplayP3: TSWColorSpace
```

### linearRec2020

```swift title="Declaration"
@objc public static var linearRec2020: TSWColorSpace
```

### extendedSRGB

```swift title="Declaration"
@objc public static var extendedSRGB: TSWColorSpace
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWColorSpace) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

