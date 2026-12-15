---
title: "TSWBlendEquation"
sidebar_label: "TSWBlendEquation"
description: "Public class TSWBlendEquation in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBlendEquation: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(rawValue: Int)
```

## Properties

### rawValue

```swift title="Declaration"
@objc public var rawValue: Int
```

### isValid

```swift title="Declaration"
@objc public var isValid: Bool
```

### add

```swift title="Declaration"
@objc public static var add: TSWBlendEquation
```

### subtract

```swift title="Declaration"
@objc public static var subtract: TSWBlendEquation
```

### reverseSubtract

```swift title="Declaration"
@objc public static var reverseSubtract: TSWBlendEquation
```

### min

```swift title="Declaration"
@objc(minCase) public static var min: TSWBlendEquation
```

### max

```swift title="Declaration"
@objc(maxCase) public static var max: TSWBlendEquation
```

### addEquation

```swift title="Declaration"
@objc public static var addEquation: TSWBlendEquation
```

### subtractEquation

```swift title="Declaration"
@objc public static var subtractEquation: TSWBlendEquation
```

### reverseSubtractEquation

```swift title="Declaration"
@objc public static var reverseSubtractEquation: TSWBlendEquation
```

### minEquation

```swift title="Declaration"
@objc public static var minEquation: TSWBlendEquation
```

### maxEquation

```swift title="Declaration"
@objc public static var maxEquation: TSWBlendEquation
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWBlendEquation) -> Bool
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialFacades.swift` and module `ThreeObjC`.

