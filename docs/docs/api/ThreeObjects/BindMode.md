---
title: "BindMode"
sidebar_label: "BindMode"
description: "How a skinned mesh binds to its skeleton."
---

```swift title="Declaration"
public enum BindMode: String, Sendable, Hashable
```

How a skinned mesh binds to its skeleton.

```js
skinnedMesh.bindMode = THREE.AttachedBindMode;
```

```swift
skinnedMesh.bindMode = AttachedBindMode
```

## Enumeration Cases

### attached

```swift title="Declaration"
case attached = "attached"
```

The skinned mesh shares the same world space as the skeleton.

### detached

```swift title="Declaration"
case detached = "detached"
}
```

The skinned mesh uses its own bind matrix independently of its world transform.

Defined in `Sources/ThreeObjects/Meshes/SkinnedMesh.swift` and module `ThreeObjects`.

