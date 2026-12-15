---
title: "ThreeTextures"
sidebar_label: "ThreeTextures"
description: "Public API reference for the ThreeTextures module."
---

Public API reference for `ThreeTextures`. Texture models and native image, canvas, and video sources.

## Types

- [`CGContextCanvas`](CGContextCanvas.md) — A bitmap-backed Canvas2D surface built on CGContext.
- [`Canvas2D`](Canvas2D.md) — A two-dimensional drawing surface that can back a CanvasTexture.
- [`CanvasTexture`](CanvasTexture.md) — Creates a texture from a two-dimensional canvas.
- [`CompressedArrayTexture`](CompressedArrayTexture.md) — Creates a two-dimensional array texture based on data in compressed form.
- [`CompressedCubeTexture`](CompressedCubeTexture.md) — Creates a cube texture based on data in compressed form.
- [`CompressedTexture`](CompressedTexture.md) — Creates a texture based on data in compressed form.
- [`CubeDepthTexture`](CubeDepthTexture.md) — A cube depth texture that stores depth information for each cube face.
- [`CubeTexture`](CubeTexture.md) — Creates a cube texture made up of six images.
- [`Data3DTexture`](Data3DTexture.md) — Creates a three-dimensional texture from raw data.
- [`DataArrayTexture`](DataArrayTexture.md) — Creates an array of textures directly from raw buffer data.
- [`DataTexture`](DataTexture.md) — Creates a texture directly from raw buffer data.
- [`DepthCompareFunction`](DepthCompareFunction.md) — The depth comparison function used for depth textures.
- [`DepthTexture`](DepthTexture.md) — Creates a texture that stores the depth information of a rendering.
- [`ExternalTexture`](ExternalTexture.md) — A texture created externally with the same renderer context.
- [`FlakesTexture`](FlakesTexture.md) — Generates a normal-map image with small random flakes for car-paint materials.
- [`FramebufferTexture`](FramebufferTexture.md) — A texture that receives pixels copied from the current framebuffer.
- [`HTMLTexture`](HTMLTexture.md) — Creates a texture from a two-dimensional canvas element.
- [`ImageDimensions`](ImageDimensions.md) — The pixel dimensions of an image source.
- [`ImageSource`](ImageSource.md) — A native image that can back a texture.
- [`ImageUtils`](ImageUtils.md) — Utility helpers for native image sources.
- [`Source`](Source.md) — Deprecated alias for TextureSource.
- [`Texture`](Texture.md) — Base class for all textures.
- [`TextureMipmap`](TextureMipmap.md) — A single mip level of a texture.
- [`TextureSource`](TextureSource.md) — The data source of a texture.
- [`TextureUtils`](TextureUtils.md) — Utility functions for texture transforms and byte size calculations.
- [`TextureUtilsError`](TextureUtilsError.md) — Errors reported by texture utility calculations.
- [`VideoFrameSource`](VideoFrameSource.md) — A native video frame source for VideoTexture.
- [`VideoFrameTexture`](VideoFrameTexture.md) — A texture updated explicitly with video frames.
- [`VideoTexture`](VideoTexture.md) — A texture backed by a video frame source.

## Top-level Declarations

- `AlwaysCompare` (let) — Always passes the depth comparison.
- `EqualCompare` (let) — Passes when the incoming depth is equal to the stored depth.
- `GreaterCompare` (let) — Passes when the incoming depth is greater than the stored depth.
- `GreaterEqualCompare` (let) — Passes when the incoming depth is greater than or equal to the stored depth.
- `LessCompare` (let) — Passes when the incoming depth is less than the stored depth.
- `LessEqualCompare` (let) — Passes when the incoming depth is less than or equal to the stored depth.
- `NeverCompare` (let) — Never passes the depth comparison.
- `NotEqualCompare` (let) — Passes when the incoming depth is not equal to the stored depth.
- `contain` (func) — Scales the texture as large as possible within its surface without cropping or stretching.
- `cover` (func) — Scales the texture to the smallest possible size to fill the surface without empty space.
- `createCanvasElement` (func) — Creates a two-dimensional canvas element for texture and image utilities.
- `fill` (func) — Configures the texture to the default identity transformation.
- `getByteLength` (func) — Determines how many bytes are needed to represent a texture with the given dimensions, format, and type.
