---
title: "MetalCubeRenderTarget"
sidebar_label: "MetalCubeRenderTarget"
description: "A cube texture target produced by PMREMGenerator."
---

```swift title="Declaration"
public final class MetalCubeRenderTarget
```

A cube texture target produced by `PMREMGenerator`.

The target owns a six-face `rgba16Float` Metal cube texture with prefiltered mip levels.
`texture` is a linear half-float `CubeTexture` with `isPMREMTexture` and
`isRenderTargetTexture` set, ready to assign to `Scene.environment` or `Material.envMap`.

```js
const pmremGenerator = new THREE.PMREMGenerator( renderer );
const envMap = pmremGenerator.fromEquirectangular( equirectTexture ).texture;
scene.environment = envMap;
```

```swift
let pmremGenerator = PMREMGenerator(renderer: renderer)
let envMap = try pmremGenerator.fromEquirectangular(equirectTexture).texture
scene.environment = envMap
```

## Properties

### width

```swift title="Declaration"
public let width: Int
```

The cube face size in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The cube face size in pixels.

### pixelFormat

```swift title="Declaration"
public let pixelFormat: MTLPixelFormat
```

The pixel format of every cube face and mip level.

### texture

```swift title="Declaration"
public let texture: CubeTexture
```

The cube texture wrapper that samples the rendered faces.

### mipLevelCount

```swift title="Declaration"
public let mipLevelCount: Int
```

The number of mip levels owned by the cube texture.

### isDisposed

```swift title="Declaration"
public var isDisposed: Bool
```

Whether the target's Metal texture has been released.

## Methods

### readFaceRGBA

```swift title="Declaration"
public func readFaceRGBA(face: Int) throws -> [CGFloat]
```

Reads one cube face at mip level zero as linear RGBA floats.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the cube texture owned by this target.

The returned PMREM targets belong to the caller and are not disposed by
`PMREMGenerator.dispose()`. Disposing a target makes subsequent renders skip it.

```js
cubeRenderTarget.dispose();
```

```swift
cubeRenderTarget.dispose()
```

Defined in `Sources/ThreeRenderMetal/Core/MetalCubeRenderTarget.swift` and module `ThreeRenderMetal`.

