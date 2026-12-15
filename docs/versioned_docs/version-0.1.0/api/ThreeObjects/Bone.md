---
title: "Bone"
sidebar_label: "Bone"
description: "A bone which is part of a Skeleton."
---

```swift title="Declaration"
open class Bone: Object3D
```

A bone which is part of a `Skeleton`.

The skeleton in turn is used by the `SkinnedMesh`.

```js
const root = new THREE.Bone();
const child = new THREE.Bone();
root.add( child );
child.position.y = 5;
```

```swift
let root = Bone()
let child = Bone()
root.add(child)
child.position.y = 5
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeObjects/Bone.swift` and module `ThreeObjects`.

