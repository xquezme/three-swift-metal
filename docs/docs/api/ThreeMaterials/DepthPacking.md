---
title: "DepthPacking"
sidebar_label: "DepthPacking"
description: "The depth packing format of a depth material."
---

```swift title="Declaration"
public enum DepthPacking: Int, Sendable, Hashable
```

The depth packing format of a depth material.

```js
material.depthPacking = THREE.RGBADepthPacking;
```

```swift
material.depthPacking = RGBADepthPacking
```

## Enumeration Cases

### basic

```swift title="Declaration"
case basic = 3200
```

### rgba

```swift title="Declaration"
case rgba = 3201
```

### rgb

```swift title="Declaration"
case rgb = 3202
```

### rg

```swift title="Declaration"
case rg = 3203
```

Defined in `Sources/ThreeMaterials/Basic/DepthPacking.swift` and module `ThreeMaterials`.

