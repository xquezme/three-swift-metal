---
title: "Uint16BufferAttribute"
sidebar_label: "Uint16BufferAttribute"
description: "Convenience attribute backed by 16-bit unsigned integer storage."
---

```swift title="Declaration"
public final class Uint16BufferAttribute: BufferAttribute
```

Convenience attribute backed by 16-bit unsigned integer storage.

```js
const attribute = new THREE.Uint16BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Uint16BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [UInt16] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Uint16BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

