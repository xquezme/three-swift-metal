---
title: "TextureUtilsError"
sidebar_label: "TextureUtilsError"
description: "Errors reported by texture utility calculations."
---

```swift title="Declaration"
public enum TextureUtilsError: Error, Sendable, Equatable
```

Errors reported by texture utility calculations.

## Enumeration Cases

### unknownTextureType

```swift title="Declaration"
case unknownTextureType(TextureDataType)
```

The texture data type has no defined element byte length.

### unableToDetermineByteLength

```swift title="Declaration"
case unableToDetermineByteLength(TextureFormat)
```

The texture format has no defined byte length calculation.

Defined in `Sources/ThreeTextures/Utilities/TextureUtils.swift` and module `ThreeTextures`.

