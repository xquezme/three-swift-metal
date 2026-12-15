---
title: "Uint32BufferAttribute"
sidebar_label: "Uint32BufferAttribute"
description: "Convenience attribute backed by 32-bit unsigned integer storage."
---

```swift title="Declaration"
public final class Uint32BufferAttribute: BufferAttribute
```

Convenience attribute backed by 32-bit unsigned integer storage.

```js
const attribute = new THREE.Uint32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Uint32BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [UInt32] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Uint32BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

