---
title: "TextureWrapping"
sidebar_label: "TextureWrapping"
description: "The texture coordinate wrapping mode."
---

```swift title="Declaration"
public enum TextureWrapping: Int, Sendable, Hashable
```

The texture coordinate wrapping mode.

```js
texture.wrapS = THREE.RepeatWrapping;
```

```swift
texture.wrapS = RepeatWrapping
```

## Enumeration Cases

### repeatMode

```swift title="Declaration"
case repeatMode = 1000
```

### clampToEdge

```swift title="Declaration"
case clampToEdge = 1001
```

### mirroredRepeat

```swift title="Declaration"
case mirroredRepeat = 1002
```

Defined in `Sources/ThreeCore/Core/TextureWrapping.swift` and module `ThreeCore`.

