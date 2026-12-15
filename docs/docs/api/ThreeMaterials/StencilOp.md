---
title: "StencilOp"
sidebar_label: "StencilOp"
description: "A stencil operation used by a material."
---

```swift title="Declaration"
public enum StencilOp: Int, Sendable, Hashable
```

A stencil operation used by a material.

```js
material.stencilFail = THREE.InvertStencilOp;
```

```swift
material.stencilFail = InvertStencilOp
```

## Enumeration Cases

### zero

```swift title="Declaration"
case zero = 0
```

### keep

```swift title="Declaration"
case keep = 7680
```

### replace

```swift title="Declaration"
case replace = 7681
```

### increment

```swift title="Declaration"
case increment = 7682
```

### decrement

```swift title="Declaration"
case decrement = 7683
```

### incrementWrap

```swift title="Declaration"
case incrementWrap = 34055
```

### decrementWrap

```swift title="Declaration"
case decrementWrap = 34056
```

### invert

```swift title="Declaration"
case invert = 5386
```

Defined in `Sources/ThreeMaterials/Basic/StencilOp.swift` and module `ThreeMaterials`.

