---
title: Loaders
sidebar_label: Loaders
description: Load glTF, FBX, OBJ, PLY, STL, compressed textures, and other asset formats.
sidebar_position: 1
---

`ThreeLoaders` converts files and URLs into ThreeSwift scenes, geometries, textures, and audio buffers. Loader classes follow the Three.js loader API.

## Load a glTF scene

`GLTFLoader` reads `.gltf` and `.glb` files. It loads external buffers and images relative to `path` or `resourcePath`.

```js
const loader = new GLTFLoader();
const gltf = await loader.loadAsync( 'models/duck.gltf' );
scene.add( gltf.scene );
const animations = gltf.animations;
```

```swift
let loader = GLTFLoader()
let gltf = try await loader.loadAsync("models/duck.gltf") as? GLTFLoaderResult
scene.add(gltf?.scene ?? Group())
let animations = gltf?.animations ?? []
```

## Load geometry

`PLYLoader`, `STLLoader`, `OBJLoader`, `FBXLoader`, and other model loaders return buffers, groups, or scenes.

```js
const geometry = await new PLYLoader().loadAsync( 'models/model.ply' );
scene.add( new THREE.Mesh( geometry ) );
```

```swift
let geometry = try await PLYLoader().loadAsync("models/model.ply") as? BufferGeometry
scene.add(Mesh(geometry ?? BufferGeometry()))
```

## Load compressed textures

`KTXLoader` reads KTX 1 containers. `DDSLoader` reads DDS containers with S3TC, ETC1, BPTC, and uncompressed formats. Both return `TexData` with mip levels.

```js
const texture = await new KTXLoader().loadAsync( 'textures/grass.ktx' );
```

```swift
let texture = try await KTXLoader().loadAsync("textures/grass.ktx") as? TexData
```

## Format groups

| Group | Formats |
| --- | --- |
| Scenes | glTF, FBX, Collada, USD and USDZ, 3DS, Object JSON |
| Meshes | OBJ and MTL, STL, PLY, 3MF, AMF, LDraw, PCD, XYZ |
| Textures | PNG, JPEG, WebP, TIFF, TGA, DDS, KTX, KTX2, PVR, EXR, HDR, RGBE, LUT |
| Vector and data | SVG, PDB, MDD, NRRD, VOX, G-code, VRML |
| Audio | `AudioLoader` |

:::note
`GLTFLoader` reports typed errors for codec hooks that are not available. Check the [ThreeLoaders](../modules/ThreeLoaders.md) page for limits.
:::
