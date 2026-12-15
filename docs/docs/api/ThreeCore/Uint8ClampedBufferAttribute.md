---
title: "Uint8ClampedBufferAttribute"
sidebar_label: "Uint8ClampedBufferAttribute"
description: "Convenience attribute backed by 8-bit clamped unsigned integer storage."
---

```swift title="Declaration"
public final class Uint8ClampedBufferAttribute: BufferAttribute
```

Convenience attribute backed by 8-bit clamped unsigned integer storage.

```js
const attribute = new THREE.Uint8ClampedBufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Uint8ClampedBufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [CGFloat] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Uint8ClampedBufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

