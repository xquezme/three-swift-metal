---
title: "ShadowMesh"
sidebar_label: "ShadowMesh"
description: "A mesh that projects a planar shadow from a reference shadow-casting mesh."
---

```swift title="Declaration"
public final class ShadowMesh: Mesh
```

A mesh that projects a planar shadow from a reference shadow-casting mesh.

```js
const cubeShadow = new ShadowMesh( cube );
scene.add( cubeShadow );
```

```swift
let mesh = ShadowMesh(mesh: cube)
scene.add(mesh)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(mesh: Mesh)
```

Creates a shadow mesh for a reference mesh.

## Properties

### meshMatrix

```swift title="Declaration"
public var meshMatrix: Matrix4
```

The world matrix of the reference mesh.

## Methods

### update

```swift title="Declaration"
public func update(plane: Plane, lightPosition4D: Vector4)
```

Projects the reference mesh onto a plane from a light position.

Defined in `Sources/ThreeObjects/Meshes/ShadowMesh.swift` and module `ThreeObjects`.

