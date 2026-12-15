---
title: "ThreeRenderMetal"
sidebar_label: "ThreeRenderMetal"
description: "Public API reference for the ThreeRenderMetal module."
---

Public API reference for `ThreeRenderMetal`. Metal renderer, shadow maps, render targets, shaders, and readback.

## Types

- [`CAMetalLayerCanvas`](CAMetalLayerCanvas.md) — A Metal canvas that acquires drawables and presents frames through a CAMetalLayer.
- [`ClippingContext`](ClippingContext.md) — Tracks union and intersection clipping planes for a scene and its clipping groups.
- [`MTKViewCanvas`](MTKViewCanvas.md) — A MetalCanvas backed by an MTKView.
- [`MetalAppLifecycle`](MetalAppLifecycle.md) — Tracks application lifecycle transitions and system memory warnings for a Metal render host.
- [`MetalBinaryArchiveError`](MetalBinaryArchiveError.md) — Errors raised while building or serializing Metal binary archives.
- [`MetalCanvas`](MetalCanvas.md) — A render destination that MetalRenderer draws into.
- [`MetalCaptureError`](MetalCaptureError.md) — Errors raised by Metal GPU frame capture.
- [`MetalCubeRenderTarget`](MetalCubeRenderTarget.md) — A cube texture target produced by PMREMGenerator.
- [`MetalDeviceCapabilities`](MetalDeviceCapabilities.md) — A snapshot of the capabilities exposed by the renderer's Metal device.
- [`MetalDisplayTraits`](MetalDisplayTraits.md) — A snapshot of display, scaling, refresh-rate, and accessibility environment traits.
- [`MetalFrameCapture`](MetalFrameCapture.md) — Starts and stops Metal GPU frame captures for profiling renderer workloads.
- [`MetalFrameMetrics`](MetalFrameMetrics.md) — A snapshot of frame timing statistics collected by a render host.
- [`MetalFrameMetricsRecorder`](MetalFrameMetricsRecorder.md) — An actor that accumulates frame timestamps and publishes frame timing snapshots.
- [`MetalGestureEvent`](MetalGestureEvent.md) — A continuous gesture event delivered by a platform view.
- [`MetalGestureKind`](MetalGestureKind.md) — The kind of continuous gesture recognized by a platform view.
- [`MetalHeapAllocator`](MetalHeapAllocator.md) — A Metal heap allocator for sub-allocating buffers and textures from shared device memory.
- [`MetalKeyEvent`](MetalKeyEvent.md) — A keyboard event delivered by a platform view.
- [`MetalModifiers`](MetalModifiers.md) — Keyboard and pointer modifier flags.
- [`MetalPipelineArchive`](MetalPipelineArchive.md) — A wrapper for compiling render, compute, and mesh pipeline functions into a reusable
- [`MetalPoint`](MetalPoint.md) — A two-dimensional point in view or pixel coordinates.
- [`MetalPointerButton`](MetalPointerButton.md) — A pointer button identifier.
- [`MetalPointerEvent`](MetalPointerEvent.md) — A pointer or touch event delivered by a platform view.
- [`MetalRayTracingError`](MetalRayTracingError.md) — Errors raised while building or tracing Metal acceleration structures.
- [`MetalRayTracingHit`](MetalRayTracingHit.md) — The intersection of a ray with the acceleration structure.
- [`MetalRayTracingInstance`](MetalRayTracingInstance.md) — An explicit bottom-level geometry and transform pair for acceleration structure builds.
- [`MetalRayTracingRay`](MetalRayTracingRay.md) — A ray to trace against a MetalRayTracingScene.
- [`MetalRayTracingScene`](MetalRayTracingScene.md) — A Metal hardware ray tracing scene built from ThreeSwift scene geometry.
- [`MetalReadback`](MetalReadback.md) — A CPU copy of an offscreen render target in tightly packed RGBA8 pixel order.
- [`MetalRenderError`](MetalRenderError.md) — Errors raised while creating Metal resources or executing renderer work.
- [`MetalRenderHost`](MetalRenderHost.md) — A Metal render host that drives a PlatformMetalView, a MetalRenderer, and app lifecycle events.
- [`MetalRenderTarget`](MetalRenderTarget.md) — An offscreen color and optional depth texture pair that MetalRenderer can draw into.
- [`MetalRenderer`](MetalRenderer.md) — A Metal-backed renderer exposing the Three.js WebGLRenderer options and frame entry points.
- [`MetalScrollEvent`](MetalScrollEvent.md) — A scroll wheel or trackpad scroll event.
- [`MetalView`](MetalView.md) — A SwiftUI view that hosts a PlatformMetalView and MetalRenderHost.
- [`MetalViewEvent`](MetalViewEvent.md) — An input event delivered by a platform Metal view.
- [`OffscreenMetalCanvas`](OffscreenMetalCanvas.md) — A headless render canvas backed by a 2D Metal texture.
- [`PMREMGenerator`](PMREMGenerator.md) — Generates prefiltered mipmapped radiance environment maps for image-based lighting.
- [`PlatformMetalView`](PlatformMetalView.md) — A MetalKit view configured for ThreeSwift rendering, lifecycle-aware frame pacing, and input events.
- [`ShaderChunk`](ShaderChunk.md) — Registry of shader chunks matching the Three.js ShaderChunk namespace.
- [`ShaderLib`](ShaderLib.md) — Built-in shader definitions matching the Three.js ShaderLib namespace.
- [`ShadowMapConfig`](ShadowMapConfig.md) — Shadow map configuration mirroring the Three.js renderer.shadowMap object.
- [`ShadowMapType`](ShadowMapType.md) — The filtering algorithm used when sampling shadow maps.
- [`ToneMapping`](ToneMapping.md) — The tone mapping operator applied to rendered output.
- [`WebGL`](WebGL.md) — Native platform capability checks corresponding to the browser WebGL utility.
- [`WebGLCubeRenderTarget`](WebGLCubeRenderTarget.md) — A cube render target compatible with the Three.js WebGLCubeRenderTarget surface.
- [`WebGLTextureUtils`](WebGLTextureUtils.md) — Native texture blitting utilities corresponding to the WebGL texture helper.
- [`WebGLUtils`](WebGLUtils.md) — Native Metal replacement for the WebGL type and format conversion helper.
- [`WebGPU`](WebGPU.md) — Native platform capability checks corresponding to the browser WebGPU utility.
- [`WebGPUTextureUtils`](WebGPUTextureUtils.md) — Native texture blitting utilities corresponding to the WebGPU texture helper.

## Top-level Declarations

- `ACESFilmicToneMapping` (let) — Applies the ACES Filmic tone mapping operator.
- `AgXToneMapping` (let) — Applies the AgX tone mapping operator.
- `CineonToneMapping` (let) — Applies the Cineon filmic tone mapping operator.
- `CustomToneMapping` (let) — Applies the custom identity tone mapping operator.
- `LinearToneMapping` (let) — Applies exposure-only linear tone mapping.
- `NeutralToneMapping` (let) — Applies the Khronos PBR Neutral tone mapping operator.
- `NoToneMapping` (let) — Disables tone mapping.
- `ReinhardToneMapping` (let) — Applies the Reinhard tone mapping operator.
