---
title: "Uint8BufferAttribute"
sidebar_label: "Uint8BufferAttribute"
description: "Convenience attribute backed by 8-bit unsigned integer storage."
---

```swift title="Declaration"
public final class Uint8BufferAttribute: BufferAttribute
```

Convenience attribute backed by 8-bit unsigned integer storage.

```js
const attribute = new THREE.Uint8BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Uint8BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [UInt8] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Uint8BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

