---
title: "TSWTypedArray"
sidebar_label: "TSWTypedArray"
description: "Public class TSWTypedArray in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTypedArray: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(values: [CGFloat], kind: TSWTypedArrayKind)
```

### init (3)

```swift title="Declaration"
public init(kind: TSWTypedArrayKind, length: Int)
```

### init (4)

```swift title="Declaration"
public init(buffer: TSWTypedArrayBuffer, kind: TSWTypedArrayKind)
```

### init (5)

```swift title="Declaration"
public init(buffer: TSWTypedArrayBuffer, kind: TSWTypedArrayKind, byteOffset: Int, length: Int)
```

## Properties

### kind

```swift title="Declaration"
@objc public var kind: TSWTypedArrayKind
```

### buffer

```swift title="Declaration"
@objc public var buffer: TSWTypedArrayBuffer
```

### byteOffset

```swift title="Declaration"
@objc public var byteOffset: Int
```

### length

```swift title="Declaration"
@objc public var length: Int
```

### byteLength

```swift title="Declaration"
@objc public var byteLength: Int
```

### elements

```swift title="Declaration"
@objc public var elements: [CGFloat]
```

## Methods

### getElement

```swift title="Declaration"
public func getElement(at index: Int) -> CGFloat
```

### setElement

```swift title="Declaration"
public func setElement(at index: Int, value element: CGFloat)
```

### set

```swift title="Declaration"
public func set(_ values: [CGFloat])
```

### set (2)

```swift title="Declaration"
public func set(_ values: [CGFloat], offset: Int)
```

### set (3)

```swift title="Declaration"
public func set(_ values: TSWTypedArray)
```

### set (4)

```swift title="Declaration"
public func set(_ values: TSWTypedArray, offset: Int)
```

### toArray

```swift title="Declaration"
@objc public func toArray() -> [CGFloat]
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWTypedArray
```

### equals

```swift title="Declaration"
public func equals(_ other: TSWTypedArray) -> Bool
```

### float32

```swift title="Declaration"
public static func float32(_ values: [CGFloat]) -> TSWTypedArray
```

### uint8

```swift title="Declaration"
public static func uint8(_ values: [UInt8]) -> TSWTypedArray
```

### uint8Clamped

```swift title="Declaration"
public static func uint8Clamped(_ values: [UInt8]) -> TSWTypedArray
```

### int8

```swift title="Declaration"
public static func int8(_ values: [Int8]) -> TSWTypedArray
```

### uint16

```swift title="Declaration"
public static func uint16(_ values: [UInt16]) -> TSWTypedArray
```

### int16

```swift title="Declaration"
public static func int16(_ values: [Int16]) -> TSWTypedArray
```

### uint32

```swift title="Declaration"
public static func uint32(_ values: [UInt32]) -> TSWTypedArray
```

### int32

```swift title="Declaration"
public static func int32(_ values: [Int32]) -> TSWTypedArray
```

Defined in `Sources/ThreeObjC/Core/TSWCoreFacades.swift` and module `ThreeObjC`.

