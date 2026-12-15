---
title: ThreeLoaders
sidebar_label: ThreeLoaders
description: Asset loaders for files, textures, audio, geometry, and glTF following the Three.js API.
sidebar_position: 16
---
Load files, textures, audio, geometry, and glTF scenes. Browser file and media APIs map to Foundation, `URLSession`, ImageIO, CoreGraphics, and AVFoundation.

## File loading

```js
const loader = new THREE.FileLoader();
loader.setResponseType( 'json' );
const data = await loader.loadAsync( 'scene.json' );
```

```swift
let loader = FileLoader().setResponseType("json")
let data = try await loader.loadAsync("scene.json")
```

## Textures and images

```js
const loader = new THREE.TextureLoader();
const texture = await loader.loadAsync( 'textures/checker.png' );
const material = new THREE.MeshBasicMaterial( { map: texture } );
```

```swift
let loader = TextureLoader()
let texture = try await loader.loadAsync("textures/checker.png") as? Texture
let material = MeshBasicMaterial(parameters: .init(map: texture))
```

## Scenes and objects

```js
const loader = new THREE.ObjectLoader();
const object = await loader.loadAsync( 'models/json/scene.json' );
scene.add( object );
```

```swift
let loader = ObjectLoader()
let object = try await loader.loadAsync("models/json/scene.json") as? Object3D
scene.add(object ?? Object3D())
```

## Audio

```js
const loader = new THREE.AudioLoader();
const audioBuffer = await loader.loadAsync( 'audio/ambient.wav' );
```

```swift
let loader = AudioLoader()
let audioBuffer = try await loader.loadAsync("audio/ambient.wav") as? AVAudioPCMBuffer
```

## Models and formats

OBJ and MTL files combine through `MaterialCreator`.

```js
const materials = await new MTLLoader().loadAsync( 'models/model.mtl' );
const loader = new OBJLoader();
loader.setMaterials( materials );
const object = await loader.loadAsync( 'models/model.obj' );
scene.add( object );
```

```swift
let materials = try await MTLLoader().loadAsync("models/model.mtl") as? MaterialCreator
let loader = OBJLoader()
loader.setMaterials(materials)
let object = try await loader.loadAsync("models/model.obj") as? Group
scene.add(object ?? Group())
```

```js
const stl = await new STLLoader().loadAsync( 'models/model.stl' );
const ply = await new PLYLoader().loadAsync( 'models/model.ply' );
scene.add( new THREE.Mesh( stl ) );
scene.add( new THREE.Mesh( ply ) );
```

```swift
let stl = try await STLLoader().loadAsync("models/model.stl") as? BufferGeometry
let ply = try await PLYLoader().loadAsync("models/model.ply") as? BufferGeometry
scene.add(Mesh(stl ?? BufferGeometry()))
scene.add(Mesh(ply ?? BufferGeometry()))
```

```js
const tga = await new TGALoader().loadAsync( 'textures/crate.tga' );
const hdr = await new HDRLoader().loadAsync( 'textures/env.hdr' );
```

```swift
let tga = try await TGALoader().loadAsync("textures/crate.tga") as? DataTexture
let hdr = try await HDRLoader().loadAsync("textures/env.hdr") as? DataTexture
```

## glTF

`GLTFLoader` reads JSON `.gltf` and binary `.glb` assets, including external buffers and images relative to `path` or `resourcePath`.

```js
const loader = new GLTFLoader();
const gltf = await loader.loadAsync( 'models/duck.gltf' );
scene.add( gltf.scene );
const animations = gltf.animations;
```

```swift
let loader = GLTFLoader()
let gltf = try await loader.loadAsync("models/duck.gltf")
scene.add(gltf.scene)
let animations = gltf.animations
```

Embedded data can be parsed directly with callbacks or async/await.

```js
loader.parse( arrayBuffer, 'models/', ( gltf ) => scene.add( gltf.scene ), onError );
```

```swift
loader.parse(data, "models/", onLoad: { gltf in
    scene.add(gltf.scene)
}, onError: { error in
    print(error.localizedDescription)
})
```

## High dynamic range and vector formats

`EXRLoader` reads scanline OpenEXR images, including uncompressed, RLE, ZIPS, and ZIP blocks, into half-float or float data textures.

```js
const exr = await new EXRLoader().loadAsync( 'textures/env.exr' );
exr.mapping = THREE.EquirectangularReflectionMapping;
scene.background = exr;
```

```swift
let exr = try await EXRLoader().loadAsync("textures/env.exr") as? DataTexture
exr?.mapping = EquirectangularReflectionMapping
scene.background = exr
```

`SVGLoader` extracts paths, shape styles, and transforms from SVG documents. Static helpers convert paths into shapes, fill/stroke materials, and stroke geometry.

```js
const data = await new SVGLoader().loadAsync( 'images/logo.svg' );
const group = new THREE.Group();
for ( const path of data.paths ) {
  const shapes = SVGLoader.createShapes( path );
  group.add( new THREE.Mesh( new THREE.ShapeGeometry( shapes ), new THREE.MeshBasicMaterial( { color: path.color } ) ) );
}
scene.add( group );
```

```swift
let data = try await SVGLoader().loadAsync("images/logo.svg") as? SVGResult
let group = Group()
for path in data?.paths ?? [] {
    let shapes = SVGLoader.createShapes(path)
    group.add(Mesh(ShapeGeometry(shapes), MeshBasicMaterial(parameters: .init(color: path.color))))
}
scene.add(group)
```

## Manufacturing and archive formats

`ThreeMFLoader` reads ZIP-based 3MF packages with relationships, model XML, components, build items, base/color materials, and textures.

```js
const model = await new ThreeMFLoader().loadAsync( 'models/3mf/truck.3mf' );
scene.add( model );
```

```swift
let model = try await ThreeMFLoader().loadAsync("models/3mf/truck.3mf") as? Group
scene.add(model ?? Group())
```

`AMFLoader` reads XML and ZIP-compressed AMF files, including materials, colors, volumes, and unit scaling.

```js
const amf = await new AMFLoader().loadAsync( 'models/amf/rook.amf' );
scene.add( amf );
```

```swift
let amf = try await AMFLoader().loadAsync("models/amf/rook.amf") as? Group
scene.add(amf ?? Group())
```

## Point clouds, toolpaths, and voxel models

`PCDLoader` reads ASCII, binary, and LZF-compressed binary point clouds into `Points`.

```js
const points = await new PCDLoader().loadAsync( 'models/pcd/cloud.pcd' );
scene.add( points );
```

```swift
let points = try await PCDLoader().loadAsync("models/pcd/cloud.pcd") as? Points
scene.add(points ?? Points(BufferGeometry()))
```

`GCodeLoader` turns `G0`/`G1` moves into per-layer or merged line groups with extruded and travel materials.

```js
const gcode = await new GCodeLoader().loadAsync( 'models/gcode/benchy.gcode' );
scene.add( gcode );
```

```swift
let gcode = try await GCodeLoader().loadAsync("models/gcode/benchy.gcode") as? Group
scene.add(gcode ?? Group())
```

`VOXLoader` returns MagicaVoxel chunks, an optional node scene graph, and static helpers for greedy meshing and 3D occupancy textures.

```js
const loader = new VOXLoader();
const result = await loader.loadAsync( 'models/vox/monu10.vox' );
scene.add( result.scene );
```

```swift
let loader = VOXLoader()
let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
if let model = result?.scene {
    scene.add(model)
}
```

## Legacy, construction, compressed, and font formats

`MD2Loader` reads Quake II `.md2` meshes with frame morph targets and embedded frame animations.

```js
const geometry = await new MD2Loader().loadAsync( 'models/md2/ogro/ogro.md2' );
const mesh = new THREE.Mesh( geometry, new THREE.MeshStandardMaterial() );
```

```swift
let geometry = try await MD2Loader().loadAsync("models/md2/ogro/ogro.md2") as? BufferGeometry
let mesh = Mesh(geometry ?? BufferGeometry(), MeshStandardMaterial())
```

`LDrawLoader` parses LDraw models and embedded or external parts with materials, building steps, faces, and edge lines.

```js
const loader = new LDrawLoader();
loader.setPartsLibraryPath( './parts/' );
await loader.preloadMaterials( 'colors.ldconfig' );
const car = await loader.loadAsync( 'models/ldraw/car.ldr' );
scene.add( car );
```

```swift
let loader = LDrawLoader()
_ = loader.setPartsLibraryPath("./parts/")
try await loader.preloadMaterials("colors.ldconfig")
let car = try await loader.loadAsync("models/ldraw/car.ldr") as? Group
scene.add(car ?? Group())
```

`PVRLoader` decodes PVR v2 and v3 PVRTC textures, including mip levels and cubemaps.

```js
const map = await new PVRLoader().loadAsync( 'textures/disturb_4bpp_rgb.pvr' );
map.colorSpace = THREE.SRGBColorSpace;
```

```swift
let map = try await PVRLoader().loadAsync("textures/disturb_4bpp_rgb.pvr") as? CompressedTexture
map?.colorSpace = SRGBColorSpace
```

`TTFLoader` parses TrueType outlines and metrics into `TTFFontData` for font and text geometry APIs.

```js
const json = await new TTFLoader().loadAsync( 'fonts/kenpixel.ttf' );
const font = new THREE.Font( json );
```

```swift
let font = try await TTFLoader().loadAsync("fonts/kenpixel.ttf") as? TTFFontData
```

## FBX

`FBXLoader` reads binary FBX 6400+ and ASCII FBX 7000+ files into `Group`,
`Mesh`, and `Bone` hierarchies with geometry, materials, and animation clips.

```js
const loader = new FBXLoader();
const object = await loader.loadAsync( 'models/fbx/model.fbx' );
scene.add( object );
```

```swift
let loader = FBXLoader()
let object = try await loader.loadAsync("models/fbx/model.fbx")
scene.add(object)
```

## Collada

`ColladaLoader` parses `.dae` XML with `XMLParser` and returns a
`ColladaResult` containing the composed scene and library identifiers.

```js
const loader = new ColladaLoader();
const result = await loader.loadAsync( 'models/collada/model.dae' );
scene.add( result.scene );
```

```swift
let loader = ColladaLoader()
let result = try await loader.loadAsync("models/collada/model.dae")
scene.add(result.scene)
```

## USD and USDZ

`USDLoader` parses ASCII USDA layers and USDZ packages; `USDZLoader` is the
deprecated alias. Binary USDC crate layers report a typed `LoaderError`.

```js
const loader = new USDLoader();
const model = await loader.loadAsync( 'models/usd/model.usdz' );
scene.add( model );
```

```swift
let loader = USDLoader()
let model = try await loader.loadAsync("models/usd/model.usdz")
scene.add(model)
```

## 3DS

`TDSLoader` reads 3DS chunk data into a group of meshes with Phong materials
and texture map references.

```js
const loader = new TDSLoader();
loader.setResourcePath( 'models/3ds/textures/' );
const object = await loader.loadAsync( 'models/3ds/model.3ds' );
scene.add( object );
```

```swift
let loader = TDSLoader()
loader.setResourcePath("models/3ds/textures/")
let object = try await loader.loadAsync("models/3ds/model.3ds")
scene.add(object)
```

## Compressed and GLTF extensions

`KTX2Loader` returns `CompressedTexture` objects for uncompressed KTX2 files.
`GLTFLoader` accepts `setKTX2Loader`, `setDRACOLoader`, and
`setMeshoptDecoder` hooks for `KHR_texture_basisu`, `KHR_draco_mesh_compression`,
and `EXT_meshopt_compression`. Basis transcoding, Draco, and meshoptimizer
decoding report typed errors until those codecs are available.

```js
const ktx2Loader = new KTX2Loader();
const gltfLoader = new GLTFLoader();
gltfLoader.setKTX2Loader( ktx2Loader );
const gltf = await gltfLoader.loadAsync( 'models/basis.gltf' );
scene.add( gltf.scene );
```

```swift
let ktx2Loader = KTX2Loader()
let gltfLoader = GLTFLoader()
gltfLoader.setKTX2Loader(ktx2Loader)
let gltf = try await gltfLoader.loadAsync("models/basis.gltf")
scene.add(gltf.scene)
```
