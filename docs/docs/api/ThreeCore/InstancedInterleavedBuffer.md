---
title: "InstancedInterleavedBuffer"
sidebar_label: "InstancedInterleavedBuffer"
description: "An instanced version of an interleaved buffer."
---

```swift title="Declaration"
public final class InstancedInterleavedBuffer: InterleavedBuffer
```

An instanced version of an interleaved buffer.

```js
const buffer = new THREE.InstancedInterleavedBuffer( new Float32Array( 12 ), 3, 2 );
```

```swift
let buffer = InstancedInterleavedBuffer(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3, 2)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ array: TypedArray = TypedArray(),
    _ stride: Int = 1,
    _ meshPerAttribute: Int = 1,
)
```

## Properties

### meshPerAttribute

```swift title="Declaration"
public var meshPerAttribute: Int
```

How often a value is repeated for consecutive instances.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: InterleavedBuffer) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> InstancedInterleavedBuffer
```

### clone (2)

```swift title="Declaration"
public override func clone(_ data: inout InterleavedBuffer.CloneData) -> InterleavedBuffer
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

Defined in `Sources/ThreeCore/Buffers/InstancedInterleavedBuffer.swift` and module `ThreeCore`.

