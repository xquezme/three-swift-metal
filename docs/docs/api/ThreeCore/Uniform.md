---
title: "Uniform"
sidebar_label: "Uniform"
description: "A global shader uniform value."
---

```swift title="Declaration"
public final class Uniform
```

A global shader uniform value.

```js
uniforms: {
  time: { value: 1.0 },
  resolution: new THREE.Uniform( new THREE.Vector2() )
};
```

```swift
let uniforms: [Uniform] = [
    Uniform(1.0),
    Uniform(Vector2())
]
```

## Initializers

### init

```swift title="Declaration"
public init(_ value: Any)
```

## Properties

### value

```swift title="Declaration"
public var value: Any
```

The uniform value.

## Methods

### clone

```swift title="Declaration"
public func clone() -> Uniform
```

Returns a new uniform with copied values from this instance.

Defined in `Sources/ThreeCore/Uniforms/Uniform.swift` and module `ThreeCore`.

