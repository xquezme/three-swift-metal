---
title: "BoxLineGeometry"
sidebar_label: "BoxLineGeometry"
description: "A geometry made of the wireframe edges of a box, useful with line materials."
---

```swift title="Declaration"
open class BoxLineGeometry: BufferGeometry
```

A geometry made of the wireframe edges of a box, useful with line materials.

```js
const geometry = new BoxLineGeometry( 1, 1, 1, 2, 2, 2 );
const mesh = new THREE.LineSegments( geometry, material );
```

```swift
let geometry = BoxLineGeometry(1, 1, 1, 2, 2, 2)
let mesh = LineSegments(geometry, material)
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ width: Float = 1,
    _ height: Float = 1,
    _ depth: Float = 1,
    _ widthSegments: Int = 1,
    _ heightSegments: Int = 1,
    _ depthSegments: Int = 1
)
```

Defined in `Sources/ThreeGeometries/BoxLineGeometry.swift` and module `ThreeGeometries`.

