---
title: "ParametricGeometry"
sidebar_label: "ParametricGeometry"
description: "A geometry generated from a parametric surface function."
---

```swift title="Declaration"
open class ParametricGeometry: BufferGeometry
```

A geometry generated from a parametric surface function.

```js
const geometry = new ParametricGeometry( ( u, v, target ) => {
  target.set( u, v, Math.cos( u ) * Math.sin( v ) );
}, 16, 16 );
```

```swift
let geometry = ParametricGeometry({ u, v in
    Vector3(u, v, cos(u) * sin(v))
}, 16, 16)
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ function: @escaping (CGFloat, CGFloat) -> Vector3,
    _ slices: Int = 8,
    _ stacks: Int = 8,
)
```

## Properties

### function

```swift title="Declaration"
public var function: (CGFloat, CGFloat) -> Vector3
```

### slices

```swift title="Declaration"
public var slices: Int
```

### stacks

```swift title="Declaration"
public var stacks: Int
```

## Methods

### copy

```swift title="Declaration"
open override func copy(_ source: BufferGeometry) -> Self
```

Copies geometry data and parameters from another parametric geometry.

Defined in `Sources/ThreeGeometries/Extrude/ParametricGeometry.swift` and module `ThreeGeometries`.

