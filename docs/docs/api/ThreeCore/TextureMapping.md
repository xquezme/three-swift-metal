---
title: "TextureMapping"
sidebar_label: "TextureMapping"
description: "The mapping applied when sampling a texture."
---

```swift title="Declaration"
public enum TextureMapping: Int, Sendable, Hashable
```

The mapping applied when sampling a texture.

```js
texture.mapping = THREE.EquirectangularReflectionMapping;
```

```swift
texture.mapping = EquirectangularReflectionMapping
```

## Enumeration Cases

### uv

```swift title="Declaration"
case uv = 300
```

### cubeReflection

```swift title="Declaration"
case cubeReflection = 301
```

### cubeRefraction

```swift title="Declaration"
case cubeRefraction = 302
```

### equirectangularReflection

```swift title="Declaration"
case equirectangularReflection = 303
```

### equirectangularRefraction

```swift title="Declaration"
case equirectangularRefraction = 304
```

Defined in `Sources/ThreeCore/Core/TextureMapping.swift` and module `ThreeCore`.

