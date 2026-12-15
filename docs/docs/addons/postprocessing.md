---
title: Post-processing
sidebar_label: Post-processing
description: Compose bloom, tone mapping, anti-aliasing, and custom shader passes with EffectComposer.
sidebar_position: 2
---

`ThreePostprocessing` runs an `EffectComposer` chain over `MetalRenderTarget` buffers. The module includes scene, shader, output, bloom, bokeh, film, FXAA, and other passes.

## Build a composer chain

```js
const composer = new EffectComposer( renderer );
composer.addPass( new RenderPass( scene, camera ) );
composer.addPass( new UnrealBloomPass( resolution, 0.8, 0.4, 0.25 ) );
composer.addPass( new OutputPass() );
composer.render();
```

```swift
let composer = try EffectComposer(renderer: renderer)
composer.addPass(RenderPass(scene: scene, camera: camera))
composer.addPass(UnrealBloomPass(resolution: resolution, strength: 0.8, radius: 0.4, threshold: 0.25))
composer.addPass(OutputPass())
composer.render()
```

## Add a shader pass

`ShaderPass` binds the read buffer to `tDiffuse` and draws a full-screen quad. Use the GLSL subset that `ThreeShaderTranspiler` accepts.

```js
const pass = new ShaderPass( {
  uniforms: { tDiffuse: { value: null }, amount: { value: 1 } },
  vertexShader: 'varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 ); }',
  fragmentShader: 'uniform sampler2D tDiffuse; uniform float amount; varying vec2 vUv; void main() { vec4 c = texture2D( tDiffuse, vUv ); float g = dot( c.rgb, vec3( 0.2126, 0.7152, 0.0722 ) ); gl_FragColor = vec4( mix( c.rgb, vec3( g ), amount ), c.a ); }'
} );
composer.addPass( pass );
```

```swift
let shader = ShaderPass.Shader(
    name: "GrayscaleShader",
    uniforms: [
        "tDiffuse": Uniform(Texture()),
        "amount": Uniform(Float(1)),
    ],
    vertexShader: "varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
    fragmentShader: "uniform sampler2D tDiffuse; uniform float amount; varying vec2 vUv; void main() { vec4 c = texture2D(tDiffuse, vUv); float g = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722)); gl_FragColor = vec4(mix(c.rgb, vec3(g), amount), c.a); }"
)
composer.addPass(ShaderPass(shader: shader))
```

## Passes

| Pass | Effect |
| --- | --- |
| `RenderPass` | Draw a scene with a camera |
| `ShaderPass` | Run a GLSL shader on the read buffer |
| `UnrealBloomPass`, `BloomPass` | Add a glow or convolution blur |
| `OutputPass` | Apply output transfer and tone mapping |
| `FXAAPass` | Smooth edges |
| `FilmPass`, `DotScreenPass`, `HalftonePass` | Add film grain, dots, or halftone patterns |
| `BokehPass`, `TiltShiftPass` | Blur depth or focus regions |
| `AfterimagePass`, `RGBShiftPass`, `VignettePass` | Add frame trails, color shifts, or vignette |

Open [ThreePostprocessing](../modules/ThreePostprocessing.md) for the full pass list and Metal notes.
