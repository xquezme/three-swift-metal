---
title: "TSWTypedArrayKind"
sidebar_label: "TSWTypedArrayKind"
description: "Public class TSWTypedArrayKind in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTypedArrayKind: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(name: String)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### isValid

```swift title="Declaration"
@objc public var isValid: Bool
```

### float32

```swift title="Declaration"
@objc public static var float32: TSWTypedArrayKind
```

### float64

```swift title="Declaration"
@objc public static var float64: TSWTypedArrayKind
```

### uint32

```swift title="Declaration"
@objc public static var uint32: TSWTypedArrayKind
```

### uint16

```swift title="Declaration"
@objc public static var uint16: TSWTypedArrayKind
```

### uint8

```swift title="Declaration"
@objc public static var uint8: TSWTypedArrayKind
```

### uint8Clamped

```swift title="Declaration"
@objc public static var uint8Clamped: TSWTypedArrayKind
```

### int32

```swift title="Declaration"
@objc public static var int32: TSWTypedArrayKind
```

### int16

```swift title="Declaration"
@objc public static var int16: TSWTypedArrayKind
```

### int8

```swift title="Declaration"
@objc public static var int8: TSWTypedArrayKind
```

## Methods

### equals

```swift title="Declaration"
public func equals(_ other: TSWTypedArrayKind) -> Bool
```

### kindWithName

```swift title="Declaration"
public static func kindWithName(_ name: String) -> TSWTypedArrayKind?
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

