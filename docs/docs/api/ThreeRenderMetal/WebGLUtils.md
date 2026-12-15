---
title: "WebGLUtils"
sidebar_label: "WebGLUtils"
description: "Native Metal replacement for the WebGL type and format conversion helper."
---

```swift title="Declaration"
public struct WebGLUtils: Sendable
```

Native Metal replacement for the WebGL type and format conversion helper.

Converts Three.js texture data types and color spaces to Metal pixel formats.

```js
const utils = new THREE.WebGLUtils( gl, extensions );
const internalFormat = utils.convert( THREE.UnsignedByteType, THREE.SRGBColorSpace );
```

```swift
let utils = WebGLUtils()
let pixelFormat = utils.convert(UnsignedByteType, SRGBColorSpace)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### convert

```swift title="Declaration"
public func convert(
    _ type: TextureDataType,
    _ colorSpace: ColorSpace = NoColorSpace,
) -> MTLPixelFormat?
```

Converts a Three.js texture data type and color space to a Metal pixel format.

Defined in `Sources/ThreeRenderMetal/Core/WebGLUtils.swift` and module `ThreeRenderMetal`.

