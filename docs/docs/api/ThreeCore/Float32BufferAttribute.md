---
title: "Float32BufferAttribute"
sidebar_label: "Float32BufferAttribute"
description: "Convenience attribute backed by 32-bit float storage."
---

```swift title="Declaration"
public final class Float32BufferAttribute: BufferAttribute
```

Convenience attribute backed by 32-bit float storage.

```js
const attribute = new THREE.Float32BufferAttribute( [ 1, 2, 3, 4 ], 2 );
```

```swift
let attribute = Float32BufferAttribute([1, 2, 3, 4], itemSize: 2)
```

## Initializers

### init

```swift title="Declaration"
public init(_ values: [CGFloat] = [], _ itemSize: Int = 1, _ normalized: Bool = false)
```

## Methods

### clone

```swift title="Declaration"
public override func clone() -> Float32BufferAttribute
```

Defined in `Sources/ThreeCore/Buffers/BufferAttribute.swift` and module `ThreeCore`.

