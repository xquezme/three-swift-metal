---
title: "InstancedBufferAttribute"
sidebar_label: "InstancedBufferAttribute"
description: "An instanced version of a buffer attribute."
---

```swift title="Declaration"
public final class InstancedBufferAttribute: BufferAttribute
```

An instanced version of a buffer attribute.

```js
const attribute = new THREE.InstancedBufferAttribute( new Float32Array( 16 ), 4, false, 2 );
```

```swift
let attribute = InstancedBufferAttribute(TypedArray([1, 2, 3, 4], kind: .float32), 4, false, 2)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ array: TypedArray = TypedArray(),
    _ itemSize: Int = 1,
    _ normalized: Bool = false,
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
public override func copy(_ source: BufferAttribute) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> InstancedBufferAttribute
```

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

Defined in `Sources/ThreeCore/Buffers/InstancedBufferAttribute.swift` and module `ThreeCore`.

