---
title: "TextureFilter"
sidebar_label: "TextureFilter"
description: "The texture magnification and minification filter."
---

```swift title="Declaration"
public enum TextureFilter: Int, Sendable, Hashable
```

The texture magnification and minification filter.

```js
renderTarget.texture.magFilter = THREE.NearestFilter;
```

```swift
renderTarget.texture.magFilter = NearestFilter
```

## Enumeration Cases

### nearest

```swift title="Declaration"
case nearest = 1003
```

### nearestMipmapNearest

```swift title="Declaration"
case nearestMipmapNearest = 1004
```

### nearestMipmapLinear

```swift title="Declaration"
case nearestMipmapLinear = 1005
```

### linear

```swift title="Declaration"
case linear = 1006
```

### linearMipmapNearest

```swift title="Declaration"
case linearMipmapNearest = 1007
```

### linearMipmapLinear

```swift title="Declaration"
case linearMipmapLinear = 1008
```

Defined in `Sources/ThreeCore/Core/TextureFilter.swift` and module `ThreeCore`.

