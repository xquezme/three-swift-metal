---
title: "ShaderPass"
sidebar_label: "ShaderPass"
description: "A post-processing pass that renders a full-screen quad with a custom GLSL shader."
---

```swift title="Declaration"
open class ShaderPass: Pass
```

A post-processing pass that renders a full-screen quad with a custom GLSL shader.

The pass binds the read buffer's texture to the uniform named by `textureID` and renders the
quad into the write buffer or the canvas. The shader must fit the GLSL subset supported by
`ThreeShaderTranspiler`: object-like defines, scalar/vector/matrix expressions, `if`/`else`,
`discard`, `texture2D`, built-in math functions (`abs`, `sign`, `floor`, `ceil`, `fract`,
`sqrt`, `pow`, `min`, `max`, `clamp`, `mix`, `step`, `smoothstep`, `dot`, `length`,
`distance`, `normalize`, `cross`, trigonometric/exponential/logarithmic functions, `mod`,
`radians`, and `degrees`), and the built-in camera matrices. Loops, user-defined functions,
uniform arrays, structs, and GLSL ES 3.00 `in`/`out` syntax are not supported; shaders with
repeated taps are unrolled or generated in Swift instead.

The pass defaults to `needsSwap = true`. Because Metal render targets store rows top-first,
the full-screen quad flips its V coordinate so the read buffer samples upright; shaders that
use `vUv` as a screen-space position see `v = 0` at the top of the image.

```js
const copyPass = new ShaderPass( CopyShader );
composer.addPass( copyPass );
```

```swift
let copyPass = ShaderPass(shader: .copy)
composer.addPass(copyPass)
```

## Nested Types

### Shader

```swift title="Declaration"
public struct Shader: Sendable
```

A value-type shader definition for `ShaderPass`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    name: String = "unspecified",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = ShaderPass.defaultVertexShader,
    fragmentShader: String,
    defines: [String: String] = [:],
)
```

Creates a shader definition.

- Parameters:
  - name: The shader name. Defaults to `"unspecified"`, matching Three.js.
  - uniforms: The uniforms. When `nil`, the definition contains a placeholder
    `tDiffuse` texture uniform.
  - vertexShader: The vertex shader source. Defaults to the copy-style vertex shader
    that assigns `vUv = uv` and projects the quad.
  - fragmentShader: The fragment shader source.
  - defines: Preprocessor definitions.

#### Properties

##### name

```swift title="Declaration"
public var name: String
```

The shader name.

##### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The shader uniforms.

##### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertex shader source.

##### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragment shader source.

##### defines

```swift title="Declaration"
public var defines: [String: String]
```

Preprocessor definitions passed to the shader material.

## Initializers

### init

```swift title="Declaration"
public init(shader: Shader, textureID: String = "tDiffuse")
```

Creates a shader pass from a shader definition.

Uniform values are cloned from the definition and the read buffer texture is bound to
the uniform named by `textureID` before every render.

- Parameters:
  - shader: The shader definition.
  - textureID: The uniform name that receives the read buffer texture.

## Properties

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = CopyShader.defaultVertexShader
```

The default vertex shader that forwards `uv` to `vUv` and projects the quad.

### textureID

```swift title="Declaration"
public let textureID: String
```

The name of the uniform that samples the read buffer. Defaults to `"tDiffuse"`.

### material

```swift title="Declaration"
public var material: ShaderMaterial
```

The material used to render the full-screen quad.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The pass uniforms, forwarded to `material`.

### fsQuad

```swift title="Declaration"
public let fsQuad: FullScreenQuad
```

The full-screen quad helper used to render the pass.

### digitalGlitch

```swift title="Declaration"
public static var digitalGlitch: ShaderPass.Shader
```

The digitalGlitch shader definition with fresh uniform values.

### acesFilmicToneMapping

```swift title="Declaration"
public static var acesFilmicToneMapping: ShaderPass.Shader
```

The acesFilmicToneMapping shader definition with fresh uniform values.

### afterimage

```swift title="Declaration"
public static var afterimage: ShaderPass.Shader
```

The afterimage shader definition with fresh uniform values.

### basic

```swift title="Declaration"
public static var basic: ShaderPass.Shader
```

The basic shader definition with fresh uniform values.

### bleachBypass

```swift title="Declaration"
public static var bleachBypass: ShaderPass.Shader
```

The bleachBypass shader definition with fresh uniform values.

### blend

```swift title="Declaration"
public static var blend: ShaderPass.Shader
```

The blend shader definition with fresh uniform values.

### bokehDepth

```swift title="Declaration"
public static var bokehDepth: ShaderPass.Shader
```

The bokeh depth shader definition with fresh uniform values.

### bokeh

```swift title="Declaration"
public static var bokeh: ShaderPass.Shader
```

The bokeh shader definition with fresh uniform values.

### brightnessContrast

```swift title="Declaration"
public static var brightnessContrast: ShaderPass.Shader
```

The brightnessContrast shader definition with fresh uniform values.

### colorCorrection

```swift title="Declaration"
public static var colorCorrection: ShaderPass.Shader
```

The color correction shader definition with fresh uniform values.

### colorify

```swift title="Declaration"
public static var colorify: ShaderPass.Shader
```

The colorify shader definition with fresh uniform values.

### convolution

```swift title="Declaration"
public static var convolution: ShaderPass.Shader
```

The convolution shader definition with fresh uniform values.

### copy

```swift title="Declaration"
public static var copy: ShaderPass.Shader
```

The copy shader definition with fresh uniform values.

### dofMipMap

```swift title="Declaration"
public static var dofMipMap: ShaderPass.Shader
```

The dofMipMap shader definition with fresh uniform values.

### depthLimitedBlur

```swift title="Declaration"
public static var depthLimitedBlur: ShaderPass.Shader
```

The depth-limited blur shader definition with fresh uniform values.

### dotScreen

```swift title="Declaration"
public static var dotScreen: ShaderPass.Shader
```

The dot screen shader definition with fresh uniform values.

### exposure

```swift title="Declaration"
public static var exposure: ShaderPass.Shader
```

The exposure shader definition with fresh uniform values.

### fxaa

```swift title="Declaration"
public static var fxaa: ShaderPass.Shader
```

The FXAA shader definition with fresh uniform values.

### film

```swift title="Declaration"
public static var film: ShaderPass.Shader
```

The film grain shader definition with fresh uniform values.

### focus

```swift title="Declaration"
public static var focus: ShaderPass.Shader
```

The focus shader definition with fresh uniform values.

### freiChen

```swift title="Declaration"
public static var freiChen: ShaderPass.Shader
```

The Frei-Chen shader definition with fresh uniform values.

### gammaCorrection

```swift title="Declaration"
public static var gammaCorrection: ShaderPass.Shader
```

The gamma correction shader definition with fresh uniform values.

### halftone

```swift title="Declaration"
public static var halftone: ShaderPass.Shader
```

The halftone shader definition with fresh uniform values.

### horizontalBlur

```swift title="Declaration"
public static var horizontalBlur: ShaderPass.Shader
```

The horizontalBlur shader definition with fresh uniform values.

### horizontalTiltShift

```swift title="Declaration"
public static var horizontalTiltShift: ShaderPass.Shader
```

The horizontal tilt-shift shader definition with fresh uniform values.

### verticalTiltShift

```swift title="Declaration"
public static var verticalTiltShift: ShaderPass.Shader
```

The vertical tilt-shift shader definition with fresh uniform values.

### hueSaturation

```swift title="Declaration"
public static var hueSaturation: ShaderPass.Shader
```

The hueSaturation shader definition with fresh uniform values.

### kaleido

```swift title="Declaration"
public static var kaleido: ShaderPass.Shader
```

The kaleido shader definition with fresh uniform values.

### luminosityHighPass

```swift title="Declaration"
public static var luminosityHighPass: ShaderPass.Shader
```

The luminosity high pass shader definition with fresh uniform values.

### luminosity

```swift title="Declaration"
public static var luminosity: ShaderPass.Shader
```

The luminosity shader definition with fresh uniform values.

### mirror

```swift title="Declaration"
public static var mirror: ShaderPass.Shader
```

The mirror shader definition with fresh uniform values.

### normalMap

```swift title="Declaration"
public static var normalMap: ShaderPass.Shader
```

The normalMap shader definition with fresh uniform values.

### output

```swift title="Declaration"
public static var output: ShaderPass.Shader
```

The output shader definition with fresh uniform values.

### poissonDenoise

```swift title="Declaration"
public static var poissonDenoise: ShaderPass.Shader
```

The Poisson denoise shader definition with fresh uniform values.

### rgbShift

```swift title="Declaration"
public static var rgbShift: ShaderPass.Shader
```

The RGB shift shader definition with fresh uniform values.

### sao

```swift title="Declaration"
public static var sao: ShaderPass.Shader
```

The scalable ambient obscurance shader definition.

### ssao

```swift title="Declaration"
public static var ssao: ShaderPass.Shader
```

The screen-space ambient occlusion shader definition.

### ssaoDepth

```swift title="Declaration"
public static var ssaoDepth: ShaderPass.Shader
```

The screen-space ambient occlusion depth shader definition.

### ssaoBlur

```swift title="Declaration"
public static var ssaoBlur: ShaderPass.Shader
```

The screen-space ambient occlusion blur shader definition.

### sepia

```swift title="Declaration"
public static var sepia: ShaderPass.Shader
```

The sepia shader definition with fresh uniform values.

### sobelOperator

```swift title="Declaration"
public static var sobelOperator: ShaderPass.Shader
```

The Sobel operator shader definition with fresh uniform values.

### technicolor

```swift title="Declaration"
public static var technicolor: ShaderPass.Shader
```

The technicolor shader definition with fresh uniform values.

### triangleBlur

```swift title="Declaration"
public static var triangleBlur: ShaderPass.Shader
```

The triangleBlur shader definition with fresh uniform values.

### unpackDepthRGBA

```swift title="Declaration"
public static var unpackDepthRGBA: ShaderPass.Shader
```

The unpackDepthRGBA shader definition with fresh uniform values.

### velocityShader

```swift title="Declaration"
public static var velocityShader: ShaderPass.Shader
```

The mesh velocity shader definition with fresh uniform values.

### verticalBlur

```swift title="Declaration"
public static var verticalBlur: ShaderPass.Shader
```

The verticalBlur shader definition with fresh uniform values.

### vignette

```swift title="Declaration"
public static var vignette: ShaderPass.Shader
```

The vignette shader definition with fresh uniform values.

### waterRefraction

```swift title="Declaration"
public static var waterRefraction: ShaderPass.Shader
```

The waterRefraction shader definition with fresh uniform values.

## Methods

### render

```swift title="Declaration"
open override func render(
    renderer: MetalRenderer,
    writeBuffer: MetalRenderTarget,
    readBuffer: MetalRenderTarget,
    deltaTime: CGFloat,
    maskActive: Bool,
)
```

Renders the shader quad into the write buffer or the canvas.

- Parameters:
  - renderer: The renderer executing the chain.
  - writeBuffer: The buffer used when the pass does not render to the canvas.
  - readBuffer: The buffer whose texture is bound to the `textureID` uniform.
  - deltaTime: The elapsed time in seconds.
  - maskActive: Whether a mask is currently active.

### setSize

```swift title="Declaration"
open override func setSize(width: Int, height: Int)
```

Updates a `Vector2` uniform named `resolution` when the shader declares one.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

### dispose

```swift title="Declaration"
open override func dispose()
```

Disposes the shader material and the full-screen quad geometry.

Defined in `Sources/ThreePostprocessing/Core/ShaderPass.swift` and module `ThreePostprocessing`.

