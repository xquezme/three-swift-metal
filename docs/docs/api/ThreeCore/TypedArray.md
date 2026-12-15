---
title: "TypedArray"
sidebar_label: "TypedArray"
description: "A typed numeric array used by buffer attributes and interleaved buffers."
---

```swift title="Declaration"
public struct TypedArray: Sendable, Equatable
```

A typed numeric array used by buffer attributes and interleaved buffers.

```js
const array = new Float32Array( [ 1, 2, 3, 4 ] );
```

```swift
let array = TypedArray([1, 2, 3, 4], kind: .float32)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

### init (2)

```swift title="Declaration"
public init(_ values: [CGFloat], kind: MathUtils.TypedArrayKind = .float32)
```

### init (3)

```swift title="Declaration"
public init(kind: MathUtils.TypedArrayKind, length: Int)
```

### init (4)

```swift title="Declaration"
public init(
    buffer: TypedArrayBuffer,
    kind: MathUtils.TypedArrayKind,
    byteOffset: Int = 0,
    length: Int? = nil,
)
```

## Properties

### kind

```swift title="Declaration"
public let kind: MathUtils.TypedArrayKind
```

The component kind of this typed array.

### buffer

```swift title="Declaration"
public let buffer: TypedArrayBuffer
```

The shared byte buffer backing this view.

### byteOffset

```swift title="Declaration"
public let byteOffset: Int
```

The byte offset of this view into its buffer.

### length

```swift title="Declaration"
public let length: Int
```

The number of elements in this view.

### byteLength

```swift title="Declaration"
public var byteLength: Int
```

The number of bytes in this view.

### elements

```swift title="Declaration"
public var elements: [CGFloat]
```

Returns all elements as an array of `CGFloat` values.

## Methods

### float32

```swift title="Declaration"
public static func float32(_ values: [CGFloat]) -> TypedArray
```

### uint8

```swift title="Declaration"
public static func uint8(_ values: [UInt8]) -> TypedArray
```

### uint8Clamped

```swift title="Declaration"
public static func uint8Clamped(_ values: [UInt8]) -> TypedArray
```

### int8

```swift title="Declaration"
public static func int8(_ values: [Int8]) -> TypedArray
```

### uint16

```swift title="Declaration"
public static func uint16(_ values: [UInt16]) -> TypedArray
```

### int16

```swift title="Declaration"
public static func int16(_ values: [Int16]) -> TypedArray
```

### uint32

```swift title="Declaration"
public static func uint32(_ values: [UInt32]) -> TypedArray
```

### int32

```swift title="Declaration"
public static func int32(_ values: [Int32]) -> TypedArray
```

### setElement

```swift title="Declaration"
public func setElement(at index: Int, _ value: CGFloat)
```

Sets one element without going through subscript writeback.

### set

```swift title="Declaration"
public func set(_ values: [CGFloat], offset: Int = 0)
```

Places the given values at the given offset.

### set (2)

```swift title="Declaration"
public func set(_ values: TypedArray, offset: Int = 0)
```

Copies values from another typed array, converting to this array's kind.

### toArray

```swift title="Declaration"
public func toArray() -> [CGFloat]
```

Returns all elements as an array of `CGFloat` values.

### copy

```swift title="Declaration"
public func copy() -> TypedArray
```

Returns a deep copy of the bytes visible in this view.

### operator ==

```swift title="Declaration"
public static func == (lhs: TypedArray, rhs: TypedArray) -> Bool
```

## Subscripts

### subscript

```swift title="Declaration"
public subscript(index: Int) -> CGFloat
```

Defined in `Sources/ThreeCore/Buffers/TypedArray.swift` and module `ThreeCore`.

