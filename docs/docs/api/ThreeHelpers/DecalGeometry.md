---
title: "DecalGeometry"
sidebar_label: "DecalGeometry"
description: "A geometry projected onto a mesh surface as a decal."
---

```swift title="Declaration"
public final class DecalGeometry: BufferGeometry
```

A geometry projected onto a mesh surface as a decal.

```js
const geometry = new DecalGeometry( mesh, position, orientation, size );
const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
const decal = new THREE.Mesh( geometry, material );
```

```swift
let geometry = DecalGeometry(mesh, position, orientation, size)
let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
let decal = Mesh(geometry, material)
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ mesh: Mesh = Mesh(),
    _ position: Vector3 = Vector3(),
    _ orientation: Euler = Euler(),
    _ size: Vector3 = Vector3(1, 1, 1),
)
```

Projects a decal onto the given mesh.

Defined in `Sources/ThreeHelpers/Pipeline/DecalGeometry.swift` and module `ThreeHelpers`.

