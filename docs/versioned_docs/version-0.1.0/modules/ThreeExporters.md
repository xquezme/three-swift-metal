---
title: ThreeExporters
sidebar_label: ThreeExporters
description: Scene and asset exporters following the Three.js add-on API.
sidebar_position: 17
---
Export geometry and scenes to OBJ, PLY, GLTF, STL, and USD. Geometry exporters merge scene hierarchies into single outputs. The glTF exporter writes scene graphs, materials, textures, and cameras.

## OBJ

```js
const exporter = new OBJExporter();
const data = exporter.parse( scene );
```

```swift
let exporter = OBJExporter()
let data = exporter.parse(scene)
```

## STL

```js
const exporter = new STLExporter();
const data = exporter.parse( mesh, { binary: true } );
```

```swift
let exporter = STLExporter()
let result = exporter.parse(mesh, STLExporter.Options(binary: true))
let data = result.data
```

## PLY

```js
const exporter = new PLYExporter();
const data = exporter.parse( scene, onDone, { binary: true, littleEndian: true } );
```

```swift
let exporter = PLYExporter()
let result = exporter.parse(
    scene,
    nil,
    PLYExporter.Options(binary: true, littleEndian: true)
)
```

## glTF 2.0

```js
const exporter = new GLTFExporter();
const data = await exporter.parseAsync( scene, { binary: true } );
```

```swift
let exporter = GLTFExporter()
let data = try await exporter.parseAsync(scene, GLTFExporter.Options(binary: true))
```

The `.gltf` JSON output is a dictionary with an embedded base64 buffer URI; pass `binary: true` for a GLB `Data` container. Materials, PNG/JPEG/WebP textures, skins, morph targets, cameras, `KHR_lights_punctual`, `KHR_materials_unlit`, `KHR_materials_emissive_strength`, `KHR_materials_clearcoat`, `KHR_materials_transmission`, `KHR_texture_transform`, and multiple animation clips are exported.

## USDZ

```js
const exporter = new USDZExporter();
const arraybuffer = await exporter.parseAsync( scene );
```

```swift
let exporter = USDZExporter()
let data = try await exporter.parseAsync(scene)
```

The exporter writes a USDA layer with `Xform`, `Mesh`, `Camera`, `UsdPreviewSurface`, and basic UsdLux prims, embeds PNG or JPEG textures with aligned entries, and packages everything in an uncompressed ZIP with 64-byte aligned file data. Compressed textures require a `USDZTextureUtils` hook through `setTextureUtils(_:)`; failures are reported as `USDZExportError` values.

## EXR

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, { type: FloatType } );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parse(dataTexture, EXRExporter.Options(type: FloatType))
```

The exporter writes scanline OpenEXR files with A, B, G, and R channels, half or float output, vertical flip, and NONE, RLE, ZIPS, or ZIP compression. PIZ compression throws `EXRExportError.unsupportedCompression(.piz)`. Renderer readback is not available; pass a `DataTexture`.

## KTX2

```js
const exporter = new KTX2Exporter();
const result = await exporter.parse( dataTexture );
```

```swift
let exporter = KTX2Exporter()
let result = try exporter.parse(dataTexture)
```

