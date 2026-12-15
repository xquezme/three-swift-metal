---
title: "TypedArrayBuffer"
sidebar_label: "TypedArrayBuffer"
description: "Shared byte storage backing one or more TypedArray views."
---

```swift title="Declaration"
public struct TypedArrayBuffer: Sendable, Equatable
```

Shared byte storage backing one or more `TypedArray` views.

```js
const buffer = new ArrayBuffer( 16 );
const view = new Float32Array( buffer, 0, 4 );
```

```swift
let buffer = TypedArrayBuffer([1, 2, 3, 4], kind: .float32)
let view = TypedArray(buffer: buffer, kind: .float32)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [CGFloat], kind: MathUtils.TypedArrayKind = .float32)
```

### init (2)

```swift title="Declaration"
public init<S: Sequence>(integerValues: S, kind: MathUtils.TypedArrayKind) where S.Element: BinaryInteger
```

### init (3)

```swift title="Declaration"
public init(kind: MathUtils.TypedArrayKind, count: Int)
```

## Properties

### byteLength

```swift title="Declaration"
public let byteLength: Int
```

The total length of the buffer in bytes.

### identifier

```swift title="Declaration"
public var identifier: ObjectIdentifier
```

An identity token shared by views of the same buffer.

## Methods

### operator ==

```swift title="Declaration"
public static func == (lhs: TypedArrayBuffer, rhs: TypedArrayBuffer) -> Bool
```

Defined in `Sources/ThreeCore/Buffers/TypedArray.swift` and module `ThreeCore`.

