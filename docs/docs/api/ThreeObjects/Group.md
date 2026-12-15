---
title: "Group"
sidebar_label: "Group"
description: "A group of objects."
---

```swift title="Declaration"
open class Group: Object3D
```

A group of objects.

This is almost identical to `Object3D`. Its purpose is to make working with
groups of objects syntactically clearer.

```js
const group = new THREE.Group();
group.add( meshA );
group.add( meshB );
scene.add( group );
```

```swift
let group = Group()
group.add(meshA)
group.add(meshB)
scene.add(group)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeObjects/Scene/Group.swift` and module `ThreeObjects`.

