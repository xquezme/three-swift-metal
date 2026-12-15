---
title: "StencilFunc"
sidebar_label: "StencilFunc"
description: "The stencil comparison function used by a material."
---

```swift title="Declaration"
public enum StencilFunc: Int, Sendable, Hashable
```

The stencil comparison function used by a material.

```js
material.stencilFunc = THREE.LessEqualStencilFunc;
```

```swift
material.stencilFunc = LessEqualStencilFunc
```

## Enumeration Cases

### never

```swift title="Declaration"
case never = 512
```

### less

```swift title="Declaration"
case less = 513
```

### equal

```swift title="Declaration"
case equal = 514
```

### lessEqual

```swift title="Declaration"
case lessEqual = 515
```

### greater

```swift title="Declaration"
case greater = 516
```

### notEqual

```swift title="Declaration"
case notEqual = 517
```

### greaterEqual

```swift title="Declaration"
case greaterEqual = 518
```

### always

```swift title="Declaration"
case always = 519
```

Defined in `Sources/ThreeMaterials/Basic/StencilFunc.swift` and module `ThreeMaterials`.

