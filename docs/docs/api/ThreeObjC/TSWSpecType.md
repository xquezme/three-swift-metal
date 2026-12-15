---
title: "TSWSpecType"
sidebar_label: "TSWSpecType"
description: "Public class TSWSpecType in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSpecType: NSObject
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

### name

```swift title="Declaration"
@objc public var name: String
```

### unknown

```swift title="Declaration"
@objc public static var unknown: TSWSpecType
```

### attribute

```swift title="Declaration"
@objc public static var attribute: TSWSpecType
```

### connection

```swift title="Declaration"
@objc public static var connection: TSWSpecType
```

### expression

```swift title="Declaration"
@objc public static var expression: TSWSpecType
```

### mapper

```swift title="Declaration"
@objc public static var mapper: TSWSpecType
```

### mapperArg

```swift title="Declaration"
@objc public static var mapperArg: TSWSpecType
```

### prim

```swift title="Declaration"
@objc public static var prim: TSWSpecType
```

### pseudoRoot

```swift title="Declaration"
@objc public static var pseudoRoot: TSWSpecType
```

### relationship

```swift title="Declaration"
@objc public static var relationship: TSWSpecType
```

### relationshipTarget

```swift title="Declaration"
@objc public static var relationshipTarget: TSWSpecType
```

### variant

```swift title="Declaration"
@objc public static var variant: TSWSpecType
```

### variantSet

```swift title="Declaration"
@objc public static var variantSet: TSWSpecType
```

## Methods

### equals

```swift title="Declaration"
@objc(equals:) public func equals(_ other: TSWSpecType) -> Bool
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

