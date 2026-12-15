---
title: "ThreePostprocessing"
sidebar_label: "ThreePostprocessing"
description: "Public API reference for the ThreePostprocessing module."
---

Public API reference for `ThreePostprocessing`. Post-processing passes and the effect composer over Metal render targets.

## Types

- [`ACESFilmicToneMappingShader`](ACESFilmicToneMappingShader.md) — Applies the ACES filmic tone mapping curve with exposure control.
- [`AfterimagePass`](AfterimagePass.md) — A post-processing pass that blends the previous frame into the current frame.
- [`AfterimageShader`](AfterimageShader.md) — The afterimage shader definition for ShaderPass.
- [`BasicShader`](BasicShader.md) — Displays a solid red half-transparent color.
- [`BleachBypassShader`](BleachBypassShader.md) — Applies a bleach bypass film look using luminance blending.
- [`BlendShader`](BlendShader.md) — Mixes two textures using a ratio and opacity.
- [`BloomPass`](BloomPass.md) — A post-processing pass that adds a Gaussian blur of the scene to itself.
- [`BlurShaderUtils`](BlurShaderUtils.md) — Sampling helpers for kernel-based post-processing shaders.
- [`BokehPass`](BokehPass.md) — A post-processing pass that applies a depth-of-field bokeh effect.
- [`BokehShader`](BokehShader.md) — The depth-of-field bokeh shader definition for BokehPass.
- [`BrightnessContrastShader`](BrightnessContrastShader.md) — Adjusts the brightness and contrast of a sampled image.
- [`ClearPass`](ClearPass.md) — A post-processing pass that clears the current read buffer or the canvas.
- [`ColorCorrectionPass`](ColorCorrectionPass.md) — A post-processing pass that applies color correction.
- [`ColorCorrectionShader`](ColorCorrectionShader.md) — The color correction shader definition for ShaderPass.
- [`ColorifyShader`](ColorifyShader.md) — Tints a sampled image with a configurable color.
- [`ConvolutionShader`](ConvolutionShader.md) — The convolution shader definition for BloomPass and ShaderPass.
- [`CopyShader`](CopyShader.md) — The full-screen copy shader definition for ShaderPass.
- [`DOFMipMapShader`](DOFMipMapShader.md) — Blends depth layers using mipmap-based depth of field.
- [`DepthLimitedBlurShader`](DepthLimitedBlurShader.md) — A depth-aware separable blur shader for SSAO-style effects.
- [`DigitalGlitch`](DigitalGlitch.md) — Applies RGB displacement and noise for a digital glitch look.
- [`DotScreenPass`](DotScreenPass.md) — A post-processing pass that applies a dot screen effect.
- [`DotScreenShader`](DotScreenShader.md) — The dot screen shader definition for ShaderPass.
- [`EffectComposer`](EffectComposer.md) — Manages a chain of post-processing passes that produce the final frame.
- [`ExposureShader`](ExposureShader.md) — Scales the sampled color by an exposure factor.
- [`FXAAPass`](FXAAPass.md) — A post-processing pass that applies FXAA antialiasing.
- [`FXAAShader`](FXAAShader.md) — The FXAA shader definition for ShaderPass.
- [`FilmPass`](FilmPass.md) — A post-processing pass that adds animated film grain.
- [`FilmShader`](FilmShader.md) — The film grain shader definition for ShaderPass.
- [`FocusShader`](FocusShader.md) — A focus/DOF blur shader that samples a hexagonal neighborhood around each pixel.
- [`FreiChenShader`](FreiChenShader.md) — A Frei-Chen edge detection shader.
- [`FullScreenQuad`](FullScreenQuad.md) — A reusable full-screen quad helper for passes that fill the viewport.
- [`GammaCorrectionPass`](GammaCorrectionPass.md) — A post-processing pass that applies gamma correction.
- [`GammaCorrectionShader`](GammaCorrectionShader.md) — The gamma correction shader definition for ShaderPass.
- [`HalftonePass`](HalftonePass.md) — A post-processing pass that applies an RGB halftone effect.
- [`HalftoneShader`](HalftoneShader.md) — The RGB halftone shader definition for HalftonePass.
- [`HorizontalBlurShader`](HorizontalBlurShader.md) — Applies a separable horizontal blur kernel.
- [`HorizontalTiltShiftShader`](HorizontalTiltShiftShader.md) — The horizontal tilt-shift blur shader definition for ShaderPass.
- [`HueSaturationShader`](HueSaturationShader.md) — Adjusts hue and saturation in YIQ color space.
- [`KaleidoShader`](KaleidoShader.md) — Applies a kaleidoscope mirror effect around the image center.
- [`LuminosityHighPassShader`](LuminosityHighPassShader.md) — The luminosity high pass shader definition for UnrealBloomPass.
- [`LuminosityShader`](LuminosityShader.md) — Converts the sampled color to luminance.
- [`MirrorShader`](MirrorShader.md) — Mirrors a sampled image across one of four sides.
- [`NormalMapShader`](NormalMapShader.md) — Converts a height map into a tangent-space normal map.
- [`OutputPass`](OutputPass.md) — A post-processing pass that applies tone mapping and output color space transfer.
- [`OutputShader`](OutputShader.md) — The output shader definition for OutputPass.
- [`Pass`](Pass.md) — Base class for all post-processing passes.
- [`PixelationPass`](PixelationPass.md) — A post-processing pass that quantizes the image into uniform pixel blocks.
- [`RGBShiftPass`](RGBShiftPass.md) — A post-processing pass that shifts the red and blue channels.
- [`RGBShiftShader`](RGBShiftShader.md) — The RGB shift shader definition for ShaderPass.
- [`RenderPass`](RenderPass.md) — A post-processing pass that renders a scene with a camera.
- [`SavePass`](SavePass.md) — A pass that saves the contents of the read buffer into a render target.
- [`SepiaShader`](SepiaShader.md) — Applies a sepia color grade with a configurable amount.
- [`ShaderPass`](ShaderPass.md) — A post-processing pass that renders a full-screen quad with a custom GLSL shader.
- [`SobelOperatorShader`](SobelOperatorShader.md) — The Sobel edge detection shader definition for ShaderPass.
- [`SobelPass`](SobelPass.md) — A post-processing pass that applies Sobel edge detection.
- [`TechnicolorPass`](TechnicolorPass.md) — A post-processing pass that applies the two-strip technicolor look.
- [`TechnicolorShader`](TechnicolorShader.md) — The two-strip technicolor shader definition for ShaderPass.
- [`TexturePass`](TexturePass.md) — A post-processing pass that renders a texture over the full screen.
- [`TiltShiftPass`](TiltShiftPass.md) — A post-processing pass that fakes a tilt-shift depth of field with horizontal and vertical
- [`TriangleBlurShader`](TriangleBlurShader.md) — Applies a triangular blur kernel.
- [`UnpackDepthRGBAShader`](UnpackDepthRGBAShader.md) — Visualizes packed depth from an RGBA depth texture.
- [`UnrealBloomPass`](UnrealBloomPass.md) — A post-processing pass that creates a mip-based bloom effect.
- [`VerticalBlurShader`](VerticalBlurShader.md) — Applies a separable vertical blur kernel.
- [`VerticalTiltShiftShader`](VerticalTiltShiftShader.md) — The vertical tilt-shift blur shader definition for ShaderPass.
- [`VignettePass`](VignettePass.md) — A post-processing pass that applies the vignette shader.
- [`VignetteShader`](VignetteShader.md) — The Eskil vignette shader definition for ShaderPass.
- [`WaterRefractionShader`](WaterRefractionShader.md) — Simulates water refraction with animated distortion and overlay blending.
