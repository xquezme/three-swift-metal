---
title: "UniformValue"
sidebar_label: "UniformValue"
description: "A value that can be cloned when a Uniform is cloned."
---

```swift title="Declaration"
public protocol UniformValue
```

A value that can be cloned when a `Uniform` is cloned.

```js
const uniform = new THREE.Uniform( new THREE.Vector3( 1, 2, 3 ) );
const copy = uniform.clone();
```

```swift
let uniform = Uniform(Vector3(1, 2, 3))
let copy = uniform.clone()
```

## Methods

### cloneUniformValue

```swift title="Declaration"
func cloneUniformValue() -> Any
```

Defined in `Sources/ThreeCore/Uniforms/Uniform.swift` and module `ThreeCore`.

