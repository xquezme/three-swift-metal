---
title: "Int32BufferAttribute"
sidebar_label: "Int32BufferAttribute"
description: "Convenience attribute backed by 32-bit signed integer storage."
---

```swift title="Declaration"
public final class Int32BufferAttribute: BufferAttribute
```

Convenience attribute backed by 32-bit signed integer storage.

```js
const attribute = new THREE.Int32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Int32BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [Int32] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Int32BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

