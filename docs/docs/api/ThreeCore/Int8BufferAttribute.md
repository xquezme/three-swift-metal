---
title: "Int8BufferAttribute"
sidebar_label: "Int8BufferAttribute"
description: "Convenience attribute backed by 8-bit signed integer storage."
---

```swift title="Declaration"
public final class Int8BufferAttribute: BufferAttribute
```

Convenience attribute backed by 8-bit signed integer storage.

```js
const attribute = new THREE.Int8BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Int8BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [Int8] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Int8BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

