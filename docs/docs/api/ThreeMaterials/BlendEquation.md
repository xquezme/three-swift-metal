---
title: "BlendEquation"
sidebar_label: "BlendEquation"
description: "The blend equation used for custom blending."
---

```swift title="Declaration"
public enum BlendEquation: Int, Sendable, Hashable
```

The blend equation used for custom blending.

```js
material.blendEquation = THREE.SubtractEquation;
```

```swift
material.blendEquation = SubtractEquation
```

## Enumeration Cases

### add

```swift title="Declaration"
case add = 100
```

### subtract

```swift title="Declaration"
case subtract = 101
```

### reverseSubtract

```swift title="Declaration"
case reverseSubtract = 102
```

### min

```swift title="Declaration"
case min = 103
```

### max

```swift title="Declaration"
case max = 104
```

Defined in `Sources/ThreeMaterials/Core/BlendEquation.swift` and module `ThreeMaterials`.

