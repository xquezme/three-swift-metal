---
title: "InstancedBufferGeometry"
sidebar_label: "InstancedBufferGeometry"
description: "An instanced version of a geometry."
---

```swift title="Declaration"
open class InstancedBufferGeometry: BufferGeometry
```

An instanced version of a geometry.

```js
const geometry = new THREE.InstancedBufferGeometry();
geometry.copy( new THREE.BoxGeometry( 1, 1, 1 ) );
geometry.instanceCount = 10;
```

```swift
let geometry = InstancedBufferGeometry()
geometry.copy(BoxGeometry(1, 1, 1))
geometry.instanceCount = 10
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### instanceCount

```swift title="Declaration"
public var instanceCount: CGFloat = .infinity
```

The instance count. The default is infinity.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

Copies the values of the given geometry to this instance.

### clone

```swift title="Declaration"
public override func clone() -> InstancedBufferGeometry
```

Returns a new instanced geometry with copied values from this instance.

### toJSON

```swift title="Declaration"
public override func toJSON() -> [String: Any]
```

Serializes the geometry into a JSON-compatible dictionary.

Defined in `Sources/ThreeGeometries/Core/InstancedBufferGeometry.swift` and module `ThreeGeometries`.

