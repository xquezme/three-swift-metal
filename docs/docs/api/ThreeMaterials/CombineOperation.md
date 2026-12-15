---
title: "CombineOperation"
sidebar_label: "CombineOperation"
description: "How an environment map is combined with the surface color."
---

```swift title="Declaration"
public enum CombineOperation: Int, Sendable, Hashable
```

How an environment map is combined with the surface color.

```js
material.combine = THREE.MixOperation;
```

```swift
material.combine = MixOperation
```

## Enumeration Cases

### multiply

```swift title="Declaration"
case multiply = 0
```

### mix

```swift title="Declaration"
case mix = 1
```

### add

```swift title="Declaration"
case add = 2
```

Defined in `Sources/ThreeMaterials/Core/CombineOperation.swift` and module `ThreeMaterials`.

