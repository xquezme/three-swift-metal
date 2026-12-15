---
title: "TextureDataType"
sidebar_label: "TextureDataType"
description: "The data type of texel components."
---

```swift title="Declaration"
public enum TextureDataType: Int, Sendable, Hashable
```

The data type of texel components.

```js
const renderTarget = new THREE.WebGLRenderTarget( 1, 1, { type: THREE.HalfFloatType } );
```

```swift
let renderTarget = RenderTarget(1, 1, .init(type: HalfFloatType))
```

## Enumeration Cases

### unsignedByte

```swift title="Declaration"
case unsignedByte = 1009
```

### byte

```swift title="Declaration"
case byte = 1010
```

### short

```swift title="Declaration"
case short = 1011
```

### unsignedShort

```swift title="Declaration"
case unsignedShort = 1012
```

### int

```swift title="Declaration"
case int = 1013
```

### unsignedInt

```swift title="Declaration"
case unsignedInt = 1014
```

### float

```swift title="Declaration"
case float = 1015
```

### halfFloat

```swift title="Declaration"
case halfFloat = 1016
```

### unsignedShort4444

```swift title="Declaration"
case unsignedShort4444 = 1017
```

### unsignedShort5551

```swift title="Declaration"
case unsignedShort5551 = 1018
```

### unsignedInt248

```swift title="Declaration"
case unsignedInt248 = 1020
```

### unsignedInt5999

```swift title="Declaration"
case unsignedInt5999 = 35902
```

### unsignedInt101111

```swift title="Declaration"
case unsignedInt101111 = 35899
```

Defined in `Sources/ThreeCore/Core/TextureDataType.swift` and module `ThreeCore`.

