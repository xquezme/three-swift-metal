---
title: "PMREMGenerator"
sidebar_label: "PMREMGenerator"
description: "Generates prefiltered mipmapped radiance environment maps for image-based lighting."
---

```swift title="Declaration"
public final class PMREMGenerator
```

Generates prefiltered mipmapped radiance environment maps for image-based lighting.

The generator converts an equirectangular texture, cubemap, or captured scene into a
`MetalCubeRenderTarget` whose mip levels store GGX-filtered radiance from a mirror at level
zero to roughness one. Sharp levels use GGX visible-normal sampling and the roughest levels
integrate a reduced source cubemap, matching the Three.js filtering strategy.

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

## Nested Types

### FromSceneOptions

```swift title="Declaration"
public struct FromSceneOptions: Sendable
```

Options for `fromScene(_:sigma:near:far:options:)`.

```js
const options = { size: 256, position: new THREE.Vector3( 0, 1, 0 ) };
```

```swift
let options = PMREMGenerator.FromSceneOptions(size: 256, position: Vector3(0, 1, 0))
```

#### Initializers

##### init

```swift title="Declaration"
public init(size: Int = 256, position: Vector3 = Vector3(0, 0, 0))
```

#### Properties

##### size

```swift title="Declaration"
public var size: Int
```

The requested PMREM face size; rounded down to a power of two and at least 256.

##### position

```swift title="Declaration"
public var position: Vector3
```

The position of the internal cube camera that captures the scene.

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer)
```

Creates a PMREM generator attached to a Metal renderer.

## Methods

### fromEquirectangular

```swift title="Declaration"
public func fromEquirectangular(
    _ equirectangular: Texture,
    renderTarget: MetalCubeRenderTarget? = nil
) throws -> MetalCubeRenderTarget
```

Generates a PMREM from an LDR or HDR equirectangular texture.

The cube face size is one quarter of the image width, rounded down to a power of two
and at least 256.

```js
const pmremTarget = pmremGenerator.fromEquirectangular( hdrTexture );
const envMap = pmremTarget.texture;
```

```swift
let pmremTarget = try pmremGenerator.fromEquirectangular(hdrTexture)
let envMap = pmremTarget.texture
```

### fromCubemap

```swift title="Declaration"
public func fromCubemap(
    _ cubemap: Texture,
    renderTarget: MetalCubeRenderTarget? = nil
) throws -> MetalCubeRenderTarget
```

Generates a PMREM from an LDR or HDR cube texture.

The cube face size matches the input face size, rounded down to a power of two and at
least 256.

```js
const pmremTarget = pmremGenerator.fromCubemap( cubeTexture );
const envMap = pmremTarget.texture;
```

```swift
let pmremTarget = try pmremGenerator.fromCubemap(cubeTexture)
let envMap = pmremTarget.texture
```

### fromScene

```swift title="Declaration"
public func fromScene(
    _ scene: Scene,
    sigma: Float = 0,
    near: Float = 0.1,
    far: Float = 100,
    options: FromSceneOptions = FromSceneOptions()
) throws -> MetalCubeRenderTarget
```

Captures a scene from six directions into a PMREM, optionally applying a Gaussian blur.

- Parameters:
  - scene: The scene to capture.
  - sigma: The blur radius in radians before GGX prefiltering.
  - near: The near plane distance of the internal cube camera.
  - far: The far plane distance of the internal cube camera.
  - options: The target face size and capture position.

```js
const pmremTarget = pmremGenerator.fromScene( envScene, 0.04, 0.1, 100 );
```

```swift
let pmremTarget = try pmremGenerator.fromScene(envScene, sigma: 0.04, near: 0.1, far: 100)
```

### compileEquirectangularShader

```swift title="Declaration"
public func compileEquirectangularShader()
```

Pre-compiles the equirectangular conversion shader.

### compileCubemapShader

```swift title="Declaration"
public func compileCubemapShader()
```

Pre-compiles the cubemap conversion shader.

### lodToRoughness

```swift title="Declaration"
public static func lodToRoughness(lod: Float, maxLod: Float) -> Float
```

Returns the roughness a PMREM mip level has been prefiltered for.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the generator's internal source resources and compiled shader state.

Targets returned by the generator belong to the caller and are not disposed.

Defined in `Sources/ThreeRenderMetal/PMREMGenerator.swift` and module `ThreeRenderMetal`.

