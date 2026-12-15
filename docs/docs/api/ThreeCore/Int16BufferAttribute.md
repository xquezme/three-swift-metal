---
title: "Int16BufferAttribute"
sidebar_label: "Int16BufferAttribute"
description: "Convenience attribute backed by 16-bit signed integer storage."
---

```swift title="Declaration"
public final class Int16BufferAttribute: BufferAttribute
```

Convenience attribute backed by 16-bit signed integer storage.

```js
const attribute = new THREE.Int16BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Int16BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [Int16] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Int16BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

