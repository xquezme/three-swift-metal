---
title: ThreePostprocessing
sidebar_label: ThreePostprocessing
description: Post-processing passes and the effect composer over Metal render targets.
sidebar_position: 15
---
Run post-processing chains over Metal render targets with `EffectComposer`. The module provides the `Pass` base class, shader and scene passes, bloom, depth of field, and shader definitions.

## Composer chain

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

The composer creates two `MetalRenderTarget` buffers from the renderer canvas size and pixel
format, or from a template render target. Pass `sampleCount` to create multisampled buffers
(`EffectComposer(renderer:sampleCount: 4)`); a template target supplies its own sample count.
Passes run in order; the last enabled pass renders to the canvas when `renderToScreen` is `true`,
and passes swap the read and write buffers when `needsSwap` is `true`.

## Custom shader passes

`ShaderPass` binds the read buffer texture to `textureID` (default `"tDiffuse"`) and renders a
full-screen quad. Shader sources must fit the GLSL subset supported by `ThreeShaderTranspiler`:
object-like defines, scalar, vector, and matrix arithmetic, swizzles, constructors, `if`/`else`,
`discard`, `texture2D`, the built-in camera matrices, and built-in math functions such as `abs`,
`sign`, `floor`, `ceil`, `fract`, `sqrt`, `pow`, `min`, `max`, `clamp`, `mix`, `step`,
`smoothstep`, `dot`, `length`, `distance`, `normalize`, `cross`, trigonometry, exponentials,
logarithms, `mod`, `radians`, and `degrees`. Loops, user-defined functions, uniform arrays,
structs, and GLSL ES 3.00 `in`/`out` syntax are unsupported. `ShaderPass` is an open class and
several effect passes subclass it to add shader uniforms or buffer-size behavior.

```js
const grayscale = {
  uniforms: {
    tDiffuse: { value: null },
    amount: { value: 1.0 }
  },
  vertexShader: `
    varying vec2 vUv;
    void main() {
      vUv = uv;
      gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
    }`,
  fragmentShader: `
    uniform sampler2D tDiffuse;
    uniform float amount;
    varying vec2 vUv;
    void main() {
      vec4 c = texture2D( tDiffuse, vUv );
      float gray = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
      gl_FragColor = vec4(mix(c.rgb, vec3(gray), amount), c.a);
    }`
};
composer.addPass( new ShaderPass( grayscale ) );
```

```swift
let grayscale = ShaderPass.Shader(
    name: "GrayscaleShader",
    uniforms: [
        "tDiffuse": Uniform(Texture()),
        "amount": Uniform(Float(1)),
    ],
    fragmentShader: """
    uniform sampler2D tDiffuse;
    uniform float amount;
    varying vec2 vUv;
    void main() {
        vec4 c = texture2D(tDiffuse, vUv);
        float gray = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
        gl_FragColor = vec4(mix(c.rgb, vec3(gray), amount), c.a);
    }
    """
)
composer.addPass(ShaderPass(shader: grayscale))
```

## Supported passes and shaders

- `RenderPass` renders a scene and camera, with clear color/alpha overrides and an override
  material.
- `ShaderPass` runs a full-screen GLSL shader through `ThreeShaderTranspiler`.
- `CopyShader` defines the copy shader and `ShaderPass.Shader.copy`.
- `ClearPass` clears color and optional depth on the read buffer or canvas.
- `TexturePass` draws a texture with `MeshBasicMaterial`, including opacity and premultiplied
  blending.
- `OutputPass` and `OutputShader` apply output transfer and optional tone mapping defines. The
  pass enables the shader's sRGB transfer only when the destination is not an sRGB attachment,
  because the renderer's sRGB targets already encode in hardware.
- `UnrealBloomPass` with `LuminosityHighPassShader` builds five mip targets with separable
  Gaussian blurs and a weighted composite. `BloomPass` with `ConvolutionShader` applies a
  separable convolution blur and adds it to the scene.
- `FXAAPass` and `FXAAShader` apply FXAA with unrolled edge-search taps; `resolution` stores
  reciprocal texel size.
- `FilmPass` with `FilmShader` adds animated grain and optional grayscale, advancing `time` by
  the frame delta.
- `DotScreenPass` with `DotScreenShader` draws a rotated dot pattern and updates `tSize` from
  the read buffer.
- `RGBShiftPass` with `RGBShiftShader`, `VignettePass` with `VignetteShader`,
  `GammaCorrectionPass` with `GammaCorrectionShader`, `ColorCorrectionPass` with
  `ColorCorrectionShader`, and `TechnicolorPass` with `TechnicolorShader` wrap their shader
  definitions with runtime uniform properties.
- `AfterimagePass` with `AfterimageShader` blends the previous frame with the current frame in
  an internal `rgba16Float` history buffer.
- `BokehPass` with `BokehShader` renders packed RGBA depth with an internal override material and
  applies a 41-tap bokeh blur controlled by `focus`, `aperture`, and `maxblur`.
- `TiltShiftPass` with `HorizontalTiltShiftShader` and `VerticalTiltShiftShader` runs the two
  tilt-shift blur stages through an internal target, updating `h` and `v` with buffer size.
- `HalftonePass` with `HalftoneShader` draws RGB halftone dots with shape, radius, rotation,
  scatter, blending mode, greyscale, and disable controls; `setSize` updates `width`/`height`.
- `PixelationPass` quantizes the read buffer into `pixelSize` blocks.
- `SobelPass` with `SobelOperatorShader` outputs Sobel gradient magnitude.

Every shader definition mirrors the Three.js uniform names and defaults and is also available
through a `ShaderPass.Shader` static property such as `.fxaa`, `.halftone`, or `.bokeh`.

## Metal notes

Metal render targets store rows top-first. Full-screen quads flip V for shader materials and
render-target maps so outputs match Three.js orientation; shaders that use `vUv` as a
screen-space position see `v = 0` at the top of the image. `RenderPass` follows Three.js by
rendering into the read buffer with `needsSwap = false`. The renderer clears color and depth at
the start of every scene render, so passes cannot rely on blending over destination contents;
`BloomPass` and `UnrealBloomPass` composite scene and bloom into the write buffer and copy the
result back into the read buffer when `needsSwap` is `false`. `MetalRenderer` has no tone mapping
or output color space settings yet, so `OutputPass` applies no tone mapping operator by default
and selects sRGB transfer from the destination pixel format. Render target depth attachments are
not sampleable, so `BokehPass` packs depth in a color attachment with an override
`ShaderMaterial`.
