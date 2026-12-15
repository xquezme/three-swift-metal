---
title: "BlendFactor"
sidebar_label: "BlendFactor"
description: "A blend factor used by custom blending."
---

```swift title="Declaration"
public enum BlendFactor: Int, Sendable, Hashable
```

A blend factor used by custom blending.

```js
material.blendSrc = THREE.OneFactor;
```

```swift
material.blendSrc = OneFactor
```

## Enumeration Cases

### zero

```swift title="Declaration"
case zero = 200
```

### one

```swift title="Declaration"
case one = 201
```

### srcColor

```swift title="Declaration"
case srcColor = 202
```

### oneMinusSrcColor

```swift title="Declaration"
case oneMinusSrcColor = 203
```

### srcAlpha

```swift title="Declaration"
case srcAlpha = 204
```

### oneMinusSrcAlpha

```swift title="Declaration"
case oneMinusSrcAlpha = 205
```

### dstAlpha

```swift title="Declaration"
case dstAlpha = 206
```

### oneMinusDstAlpha

```swift title="Declaration"
case oneMinusDstAlpha = 207
```

### dstColor

```swift title="Declaration"
case dstColor = 208
```

### oneMinusDstColor

```swift title="Declaration"
case oneMinusDstColor = 209
```

### srcAlphaSaturate

```swift title="Declaration"
case srcAlphaSaturate = 210
```

### constantColor

```swift title="Declaration"
case constantColor = 211
```

### oneMinusConstantColor

```swift title="Declaration"
case oneMinusConstantColor = 212
```

### constantAlpha

```swift title="Declaration"
case constantAlpha = 213
```

### oneMinusConstantAlpha

```swift title="Declaration"
case oneMinusConstantAlpha = 214
```

Defined in `Sources/ThreeMaterials/Core/BlendFactor.swift` and module `ThreeMaterials`.

