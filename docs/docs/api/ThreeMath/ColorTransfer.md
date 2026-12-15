---
title: "ColorTransfer"
sidebar_label: "ColorTransfer"
description: "A transfer function identifier."
---

```swift title="Declaration"
public enum ColorTransfer: String, Sendable, Hashable
```

A transfer function identifier.

```js
const transfer = THREE.ColorManagement.getTransfer( THREE.LinearSRGBColorSpace );
```

```swift
let transfer = ColorManagement.getTransfer(LinearSRGBColorSpace)
```

## Enumeration Cases

### linear

```swift title="Declaration"
case linear = "linear"
case srgb = "srgb"
}
```

Defined in `Sources/ThreeMath/Math/ColorSpace.swift` and module `ThreeMath`.

