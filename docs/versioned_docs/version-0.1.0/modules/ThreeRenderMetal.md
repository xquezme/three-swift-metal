---
title: ThreeRenderMetal
sidebar_label: ThreeRenderMetal
description: Metal renderer, shadow maps, render targets, shaders, and readback.
sidebar_position: 14
---
Render scenes with Metal. `MetalRenderer` follows the Three.js `WebGLRenderer` API and adds native Metal capabilities.

## Offscreen rendering

```js
const renderer = new THREE.WebGLRenderer();
renderer.setSize( 256, 256 );
renderer.setClearColor( 0xff0000, 1 );
renderer.clear();
```

```swift
let renderer = try MetalRenderer(offscreenWidth: 256, offscreenHeight: 256)
renderer.setSize(width: 256, height: 256)
renderer.setClearColor(Color(0xFF0000), alpha: 1)
renderer.clear()
```

## Scene rendering

```js
const scene = new THREE.Scene();
scene.background = new THREE.Color( 0x003f80 );
const mesh = new THREE.Mesh(
    new THREE.BoxGeometry( 1, 1, 1 ),
    new THREE.MeshBasicMaterial( { color: 0xff0000 } )
);
scene.add( mesh );
const camera = new THREE.PerspectiveCamera( 45, 1, 0.1, 100 );
camera.position.z = 5;
renderer.render( scene, camera );
```

```swift
let scene = Scene()
scene.background = Color(0x003f80)
let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(parameters: .init(color: 0xff0000)))
scene.add(mesh)
let camera = PerspectiveCamera(45, 1, 0.1, 100)
camera.position.z = 5
renderer.render(scene, camera)
```

## Instanced and batched meshes

```js
const material = new THREE.MeshStandardMaterial( { color: 0xffffff } );
const matrixA = new THREE.Matrix4();
const matrixB = new THREE.Matrix4().makeTranslation( 1.5, 0, 0 );
const instanced = new THREE.InstancedMesh( new THREE.BoxGeometry( 1, 1, 1 ), material, 2 );
instanced.setMatrixAt( 0, matrixA );
instanced.setMatrixAt( 1, matrixB );
instanced.instanceMatrix.needsUpdate = true;
scene.add( instanced );

const batched = new THREE.BatchedMesh( 4, 500, 1000, material );
const geometryId = batched.addGeometry( new THREE.BoxGeometry( 1, 1, 1 ) );
const instanceId = batched.addInstance( geometryId );
batched.setMatrixAt( instanceId, matrixA );
scene.add( batched );
```

```swift
let material = MeshStandardMaterial(parameters: .init(color: 0xffffff))
let matrixA = Matrix4()
var matrixB = Matrix4()
matrixB.makeTranslation(1.5, 0, 0)
let instanced = InstancedMesh(BoxGeometry(1, 1, 1), material, 2)
instanced.setMatrixAt(0, matrixA)
instanced.setMatrixAt(1, matrixB)
instanced.instanceMatrix.needsUpdate = true
scene.add(instanced)

let batched = BatchedMesh(4, 500, 1000, material)
let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
let instanceId = try batched.addInstance(geometryId)
try batched.setMatrixAt(instanceId, matrixA)
scene.add(batched)
```

`InstancedMesh` draws one geometry once per instance using cached per-instance matrix and RGB color
buffers refreshed when `instanceMatrix` or `instanceColor` versions change. `count` limits the draw,
and frustum culling uses the union instance bounds, so recompute `computeBoundingSphere()` after
moving instances when frustum culling is enabled. `MeshBasicMaterial`, `MeshLambertMaterial`,
`MeshPhongMaterial`, `MeshStandardMaterial`, and the `MeshPhysicalMaterial` core work with maps,
vertex colors, lights, shadows, fog, alpha testing, and transparency; instances with `castShadow`
write into shadow maps.

`BatchedMesh` uploads its pooled vertex and index buffers and issues one draw per active multi-draw
range with per-instance matrix and color buffer offsets. The renderer calls
`updateDrawParameters(_:_:_:_:)` with the active camera before drawing for per-instance visibility,
per-object frustum culling, and opaque or transparent sorting. Hidden and deleted instances and
deleted geometries are skipped, indexed and non-indexed batches both render, RGBA instance colors
include alpha, and batches with `castShadow` write into shadow maps.

## Lines, points, and sprites

```js
const line = new THREE.Line(
    new THREE.BufferGeometry().setFromPoints( [ new THREE.Vector3( -1, 0, 0 ), new THREE.Vector3( 1, 0, 0 ) ] ),
    new THREE.LineBasicMaterial( { color: 0xff0000 } )
);
const points = new THREE.Points(
    new THREE.BufferGeometry().setFromPoints( [ new THREE.Vector3( 0, 0.5, 0 ) ] ),
    new THREE.PointsMaterial( { color: 0x00ff00, size: 0.1 } )
);
const sprite = new THREE.Sprite( new THREE.SpriteMaterial( { color: 0x0000ff, map: texture } ) );
scene.add( line, points, sprite );
```

```swift
let line = Line(
    BufferGeometry().setFromPoints([Vector3(-1, 0, 0), Vector3(1, 0, 0)]),
    LineBasicMaterial(parameters: .init(color: 0xff0000))
)
let points = Points(
    BufferGeometry().setFromPoints([Vector3(0, 0.5, 0)]),
    PointsMaterial(parameters: .init(color: 0x00ff00, size: 0.1))
)
let sprite = Sprite(SpriteMaterial(parameters: .init(color: 0x0000ff, map: texture)))
scene.add(line, points, sprite)
```

Metal line primitives are one pixel wide and point and sprite `alphaMap` textures are not wired yet.
`LineDashedMaterial` computes per-vertex line distances, scales them by `scale`, and discards gap
fragments using `dashSize` and `gapSize`. Sprites generate their billboard quad in the vertex shader
and support `center`, `rotation`, world scale, and `sizeAttenuation`.

## Lighting and lit materials

```js
const material = new THREE.MeshStandardMaterial( { color: 0xff8800, roughness: 0.4, metalness: 0.2 } );
const mesh = new THREE.Mesh( new THREE.SphereGeometry( 1, 32, 16 ), material );
scene.add( mesh );
const light = new THREE.DirectionalLight( 0xffffff, 3 );
light.position.set( 2, 3, 4 );
scene.add( light );
renderer.render( scene, camera );
```

```swift
let material = MeshStandardMaterial(parameters: .init(color: 0xff8800, roughness: 0.4, metalness: 0.2))
let mesh = Mesh(SphereGeometry(1, 32, 16), material)
scene.add(mesh)
let light = DirectionalLight(0xffffff, 3)
light.position.set(2, 3, 4)
scene.add(light)
renderer.render(scene, camera)
```

## Tone mapping

```js
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.2;
const material = new THREE.MeshStandardMaterial( { color: 0xff8800, roughness: 0.4, metalness: 0.2 } );
const mesh = new THREE.Mesh( new THREE.SphereGeometry( 1, 32, 16 ), material );
scene.add( mesh );
renderer.render( scene, camera );
```

```swift
renderer.toneMapping = ACESFilmicToneMapping
renderer.toneMappingExposure = 1.2
let material = MeshStandardMaterial(parameters: .init(color: 0xff8800, roughness: 0.4, metalness: 0.2))
let mesh = Mesh(SphereGeometry(1, 32, 16), material)
scene.add(mesh)
renderer.render(scene, camera)
```

Supported operators are `NoToneMapping`, `LinearToneMapping`, `ReinhardToneMapping`,
`CineonToneMapping`, `ACESFilmicToneMapping`, `AgXToneMapping`, `NeutralToneMapping`, and the
identity `CustomToneMapping`, matching the Three.js formulas. Tone mapping runs on lit
materials, `MeshBasicMaterial`, lines, points, and sprites after linear lighting and before the
output transfer function; `toneMappingExposure` is a shader uniform, so exposure changes reuse
compiled pipelines. Setting `material.toneMapped = false` bypasses tone mapping for that material.

## Built-in materials and feature maps

```js
const normal = new THREE.Mesh( new THREE.SphereGeometry( 1, 24, 12 ), new THREE.MeshNormalMaterial() );
const toonMaterial = new THREE.MeshToonMaterial( { color: 0x44aadd } );
toonMaterial.gradientMap = gradientTexture;
const toon = new THREE.Mesh( new THREE.SphereGeometry( 1, 24, 12 ), toonMaterial );
const matcap = new THREE.Mesh( new THREE.SphereGeometry( 1, 24, 12 ), new THREE.MeshMatcapMaterial( { matcap: matcapTexture } ) );
const depth = new THREE.Mesh( new THREE.PlaneGeometry( 2, 2 ), new THREE.MeshDepthMaterial( { depthPacking: THREE.RGBADepthPacking } ) );
const shadow = new THREE.Mesh( new THREE.PlaneGeometry( 6, 6 ), new THREE.ShadowMaterial( { opacity: 0.5 } ) );
shadow.receiveShadow = true;

const standard = new THREE.MeshStandardMaterial( {
  map: colorMap,
  normalMap: normalMap,
  bumpMap: bumpMap,
  displacementMap: displacementMap,
  aoMap: aoMap,
  lightMap: lightMap,
  emissiveMap: emissiveMap,
  alphaMap: alphaMap
} );
standard.aoMap.channel = 1;
standard.displacementScale = 0.25;
standard.normalScale.set( 1, 1 );
standard.alphaTest = 0.5;

const physical = new THREE.MeshPhysicalMaterial( { color: 0xffffff, roughness: 0.1 } );
physical.clearcoat = 1;
physical.clearcoatRoughness = 0.05;
physical.clearcoatNormalMap = clearcoatNormal;
physical.transmission = 1;
physical.ior = 1.5;
physical.thickness = 0.5;
physical.attenuationDistance = 1;
physical.attenuationColor.set( 0.5, 0.8, 1 );
physical.transmissionMap = transmissionMap;
```

```swift
let normal = Mesh(SphereGeometry(1, 24, 12), MeshNormalMaterial())
let toonMaterial = MeshToonMaterial(parameters: .init(color: 0x44aadd))
toonMaterial.gradientMap = gradientTexture
let toon = Mesh(SphereGeometry(1, 24, 12), toonMaterial)
let matcap = Mesh(SphereGeometry(1, 24, 12), MeshMatcapMaterial(parameters: .init(matcap: matcapTexture)))
let depth = Mesh(PlaneGeometry(2, 2), MeshDepthMaterial(parameters: .init(depthPacking: RGBADepthPacking)))
let shadow = Mesh(PlaneGeometry(6, 6), ShadowMaterial(parameters: .init(opacity: 0.5)))
shadow.receiveShadow = true

let standard = MeshStandardMaterial(parameters: .init(
    map: colorMap,
    normalMap: normalMap,
    bumpMap: bumpMap,
    displacementMap: displacementMap,
    aoMap: aoMap,
    lightMap: lightMap,
    emissiveMap: emissiveMap,
    alphaMap: alphaMap
))
standard.aoMap?.channel = 1
standard.displacementScale = 0.25
standard.normalScale = Vector2(1, 1)
standard.alphaTest = 0.5

let physical = MeshPhysicalMaterial(parameters: .init(color: 0xffffff, roughness: 0.1))
physical.clearcoat = 1
physical.clearcoatRoughness = 0.05
physical.clearcoatNormalMap = clearcoatNormal
physical.transmission = 1
physical.ior = 1.5
physical.thickness = 0.5
physical.attenuationDistance = 1
physical.attenuationColor = Color(0.5, 0.8, 1)
physical.transmissionMap = transmissionMap
```

`MeshLambertMaterial`, `MeshPhongMaterial`, `MeshStandardMaterial`, and
`MeshPhysicalMaterial` share displacement, normal, bump, alpha, ambient-occlusion, light, and
emissive map chunks; roughness and metalness maps apply to the Standard/Physical path and
`specularMap` applies to Phong. `Texture.channel` selects `uv`, `uv1`, or `uv2` for each map
through injected `<MAP>_UV` defines, matching Three.js `getChannel()`. `flatShading` derives
screen-space face normals, `aoMapIntensity` and `lightMapIntensity` scale their irradiance, and
vertex colors include the alpha channel for alpha testing. Physical features include clearcoat
with map/roughness/normal maps and transmission with thickness, IOR, attenuation, and
transmission/thickness maps. `MeshBasicMaterial` and lit
materials with `wireframe = true` draw one-pixel triangle edges, and `ShadowMaterial` samples
directional, spot, and point shadow factors as lit materials to blend a transparent overlay.

## Shadows

```js
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFShadowMap;

const floor = new THREE.Mesh(
    new THREE.PlaneGeometry( 6, 6 ),
    new THREE.MeshStandardMaterial( { color: 0x808080 } )
);
floor.rotation.x = - Math.PI / 2;
floor.receiveShadow = true;
scene.add( floor );

const cube = new THREE.Mesh(
    new THREE.BoxGeometry( 1, 1, 1 ),
    new THREE.MeshStandardMaterial( { color: 0xff0000 } )
);
cube.position.y = 0.5;
cube.castShadow = true;
scene.add( cube );

const light = new THREE.DirectionalLight( 0xffffff, 2 );
light.position.set( 3, 4, 3 );
light.castShadow = true;
light.shadow.mapSize.set( 512, 512 );
light.shadow.bias = 0;
light.shadow.normalBias = 0;
scene.add( light );
renderer.render( scene, camera );
```

```swift
renderer.shadowMap.enabled = true
renderer.shadowMap.type = .pcf

let floor = Mesh(
    PlaneGeometry(6, 6),
    MeshStandardMaterial(parameters: .init(color: 0x808080))
)
floor.rotation.x = -Float.pi / 2
floor.receiveShadow = true
scene.add(floor)

let cube = Mesh(
    BoxGeometry(1, 1, 1),
    MeshStandardMaterial(parameters: .init(color: 0xff0000))
)
cube.position.y = 0.5
cube.castShadow = true
scene.add(cube)

let light = DirectionalLight(0xffffff, 2)
light.position.set(3, 4, 3)
light.castShadow = true
light.shadow.mapSize.set(512, 512)
light.shadow.bias = 0
light.shadow.normalBias = 0
scene.add(light)
renderer.render(scene, camera)
```

Directional lights with orthographic shadow cameras, spot lights with perspective shadow cameras,
and point lights with six-face cube shadow cameras render depth-only maps into `depth32Float`
textures for visible meshes with `castShadow` (materials use `Material.shadowSide` when set,
otherwise the Three.js default of inverted front / back culling). Point light cube shadows render
six 90-degree faces into a six-slice depth texture array; `mapSize.x` sets the square face size,
`shadow.camera.near` and `far` (or `light.distance` when nonzero) set the depth range, and face
selection uses the dominant axis of the light-to-fragment vector. Lit materials
(`MeshLambertMaterial`, `MeshPhongMaterial`, `MeshStandardMaterial`, and `MeshPhysicalMaterial`)
multiply direct diffuse and specular light by the shadow factor for meshes with `receiveShadow`;
ambient and hemisphere light are never shadowed, and `MeshBasicMaterial` does not receive shadows.
`shadowMap.type` selects one depth tap (`basic`) or a 3x3 PCF kernel (`pcf`, and a center-weighted
3x3 kernel for `pcfSoft`) for directional, spot, and point light shadows. `bias`, `normalBias`,
`radius`, `intensity`, `mapSize`, `autoUpdate`, and `needsUpdate` are honored on `LightShadow`.
Instanced and batched casters are supported. Shadow map textures are cached across frames and
resized when `mapSize` changes; dimensions clamp to 4096 on every axis.

## Shader materials

`ShaderMaterial` and `RawShaderMaterial` meshes render through `ThreeShaderTranspiler`. A `ShaderMaterial` receives built-in uniform declarations (`modelMatrix`, `modelViewMatrix`, `projectionMatrix`, `viewMatrix`, `normalMatrix`, `cameraPosition`, `isOrthographic`) and vertex attributes (`position`, `normal`, `uv`) when the source does not declare them; a `RawShaderMaterial` receives source verbatim and declares its own uniforms and attributes. Supported GLSL is the transpiler subset (object-like defines and conditionals, top-level declarations, one `main()`, scalar/vector/matrix arithmetic, `if`/`else`, `discard`, `texture2D`/`texture`, and `gl_FragColor`/`gl_FragData[0]`/`gl_Position`). `uniforms` values may be scalars, booleans, vectors, matrices, colours, or matching float arrays; `sampler2D` uniforms take a `Texture`, and missing or non-texture values bind a 1x1 white fallback while recording a diagnostic. Material side, depth, transparency, and premultiplied alpha state are applied; opacity and alpha test are not injected into custom shaders. Invalid GLSL, unsupported uniforms or attributes, and `GLSL3` materials skip that mesh and record a diagnostic.

```js
const material = new THREE.ShaderMaterial( {
  uniforms: {
    tint: { value: new THREE.Vector4( 1, 0, 0, 1 ) },
    map: { value: texture }
  },
  vertexShader: `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
    }
  `,
  fragmentShader: `
    uniform vec4 tint;
    uniform sampler2D map;
    varying vec2 vUv;
    void main() {
      gl_FragColor = texture2D( map, vUv ) * tint;
    }
  `
} );
const mesh = new THREE.Mesh( new THREE.BoxGeometry( 1, 1, 1 ), material );
scene.add( mesh );
renderer.render( scene, camera );
```

```swift
let material = ShaderMaterial(parameters: .init(
    uniforms: [
        "tint": Uniform(Vector4(1, 0, 0, 1)),
        "map": Uniform(texture),
    ],
    vertexShader: """
    varying vec2 vUv;
    void main() {
        vUv = uv;
        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
    }
    """,
    fragmentShader: """
    uniform vec4 tint;
    uniform sampler2D map;
    varying vec2 vUv;
    void main() {
        gl_FragColor = texture2D(map, vUv) * tint;
    }
    """
))
let mesh = Mesh(BoxGeometry(1, 1, 1), material)
scene.add(mesh)
renderer.render(scene, camera)
```

## Render targets

```js
const renderTarget = new THREE.WebGLRenderTarget( 128, 128 );
renderer.setRenderTarget( renderTarget );
renderer.render( scene, camera );
renderer.setRenderTarget( null );
renderer.render( scene, camera );
```

```swift
let renderTarget = try MetalRenderTarget(width: 128, height: 128)
renderer.setRenderTarget(renderTarget)
renderer.render(scene, camera)
renderer.setRenderTarget(nil)
renderer.render(scene, camera)
```

## Render target readback

```js
const renderTarget = new THREE.WebGLRenderTarget( 64, 64 );
renderer.setRenderTarget( renderTarget );
renderer.clear();
const pixels = new Uint8Array( 64 * 64 * 4 );
renderer.readRenderTargetPixels( renderTarget, 0, 0, 64, 64, pixels );
```

```swift
let renderTarget = try MetalRenderTarget(width: 64, height: 64)
renderer.setRenderTarget(renderTarget)
renderer.clear()
let readback = try renderer.readRenderTargetPixels()
```

A rendered target's `texture` can be assigned to `Material.map` in a later render after the target has been selected with `setRenderTarget(_:)`.

Targets accept `sampleCount` values of `1`, `2`, `4`, or `8` when the Metal device supports the requested count; invalid counts throw `MetalRenderError.invalidRenderTarget`. Multisampled targets render into multisample color and depth attachments and resolve the color attachment into a single-sample texture at the end of each pass. `texture` samples the resolved color texture and `readRenderTargetPixels(_:)` reads it back. Every render pipeline permutation keys on the target sample count, while the renderer canvas keeps its single-sample path.

```js
const renderTarget = new THREE.WebGLRenderTarget( 512, 512, { samples: 4 } );
```

```swift
let renderTarget = try MetalRenderTarget(width: 512, height: 512, sampleCount: 4)
```

## Canvas readback

```js
const renderer = new THREE.WebGLRenderer();
renderer.setSize( 64, 64 );
renderer.clear();
const gl = renderer.getContext();
const pixels = new Uint8Array( 64 * 64 * 4 );
gl.readPixels( 0, 0, 64, 64, gl.RGBA, gl.UNSIGNED_BYTE, pixels );
```

```swift
let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
renderer.clear()
let readback = try await renderer.readPixels()
```

## Native Metal capabilities

ThreeSwift exposes native Metal capabilities in addition to the Three.js rendering surface: hardware ray tracing, heap sub-allocation, binary shader archives, GPU frame capture, device capability introspection, and a MetalKit platform host with lifecycle and input event bridging.

```js
// Three.js has no direct WebGLRenderer API for hardware ray queries.
// Use MetalRayTracingScene when migrating a native ray query pipeline.
```

```swift
let tracing = try MetalRayTracingScene()
try tracing.build(from: scene)
let hit = try await tracing.trace(MetalRayTracingRay(
    origin: Vector3(-5, 0, 0),
    direction: Vector3(1, 0, 0)
))
```

`MetalRayTracingScene` builds bottom-level triangle acceleration structures from `BufferGeometry`, a top-level instance acceleration structure from `Mesh` and `InstancedMesh` transforms or explicit `MetalRayTracingInstance` values, and traces batches asynchronously through a compute kernel using `intersector<triangle_data, instancing>`. `MetalHeapAllocator` sub-allocates buffers and textures from an `MTLHeap`, `MetalPipelineArchive` adds render, compute, mesh, and library functions to an `MTLBinaryArchive` and serializes it to disk, and `MetalFrameCapture` starts `MTLCaptureManager` GPU traces. `MetalView` hosts a live scene in SwiftUI from the `ThreeRenderMetal` module. `PlatformMetalView`, `MTKViewCanvas`, `MetalRenderHost`, and `MetalAppLifecycle` connect the renderer to native MetalKit views and the full Apple platform environment: application lifecycle transitions, memory warnings, pointer, key, scroll, and gesture events, Retina backing scale, Reduce Motion accessibility frame pacing, ProMotion 120 Hz refresh, and multiple display configuration changes. `MetalDisplayTraits` exposes pixel and native scale, maximum frames per second, ProMotion state, display count, screen pixel/point sizes, Reduce Motion state, and the preferred frame rate. `MetalDeviceCapabilities` reports device limits, GPU family support, ray tracing from render, function pointers, and dynamic shader libraries. Swift Concurrency is used throughout: renderer and platform entry points are `@MainActor`, frame timing state is actor-isolated, lifecycle and display events arrive through `AsyncStream`, and GPU readback awaits completion handlers instead of blocking the main actor.


## SwiftUI hosting

`MetalView` wraps `PlatformMetalView` and `MetalRenderHost` in a SwiftUI view. It is included in `ThreeRenderMetal`; no separate module is required. The view starts the host when SwiftUI mounts it, updates the scene and camera on state changes, and disposes the host when SwiftUI removes it.

```js
// SwiftUI is an Apple platform API. Use MetalView in Swift code.
```

```swift
import SwiftUI
import ThreeSwift

struct ContentView: View {
    private let scene = Scene()
    private let camera = PerspectiveCamera(60, 1, 0.1, 100)

    var body: some View {
        MetalView(
            scene: scene,
            camera: camera,
            onFrame: { _ in camera.rotation.y += 0.01 }
        )
        .ignoresSafeArea()
    }
}
```

Use `onHostReady` to configure the renderer before the first frame. Use `onDisplayTraitsChange`, `onReduceMotionChange`, `onMemoryWarning`, `onDisplayConfigurationChange`, and `onError` to respond to platform events. Renderer parameters apply when SwiftUI creates the host.
