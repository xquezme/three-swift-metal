# Compatibility and limitations

ThreeSwift keeps the Three.js scene API and uses Metal as the only renderer. Browser-only features do not map to a native app, so ThreeSwift provides a native equivalent where one exists.

| Three.js surface | ThreeSwift status | Native equivalent |
| --- | --- | --- |
| WebGL renderer and canvas | Replaced | `MetalRenderer`, `MTKViewCanvas`, `OffscreenMetalCanvas`, `CAMetalLayerCanvas` |
| WebGPU renderer | Replaced | Metal command encoding and compute pipelines |
| TSL node graph | Partial | `ThreeNodes` graph types lower to Metal shader and compute pipelines where the node is applicable |
| GPU storage buffers | Native substitute | Metal buffers, argument buffers, heaps, and indirect command encoding |
| Browser DOM, CSS, SVG, WebXR | Not applicable | SwiftUI views, Core Animation, RealityKit or ARKit where the app needs spatial presentation |
| `HTMLTexture`, `VideoFrameTexture` | Platform-specific | `Texture` from `CGImage`, `CVPixelBuffer`, or `AVPlayerItemVideoOutput` |
| `CanvasTexture` | Migrated | Core Graphics and `CGContextCanvas` |
| Web Audio | Migrated | `ThreeAudio` over AVFoundation |
| HTTP loaders | Migrated | `URLSession` file and network loading |
| Ray tracing and acceleration structures | Migrated as Metal API | `MetalRayTracingScene` through Metal acceleration structures |
| Shader compilation | Migrated subset | `ThreeShaderTranspiler` translates common GLSL to Metal Shading Language; unsupported constructs are listed in diagnostics |

## Current limitations

- Unsupported GLSL constructs in `ShaderTranspiler` include large shader programs with advanced control flow, arrays, and some built-in functions. Use a `ShaderMaterial` with Metal Shading Language or native Metal pipeline for those cases.
- `DRACOLoader` validates and reports the documented error surface, but the Draco decoder is not bundled.
- `KTX2Loader` supports uncompressed and Zstd-supercompressed KTX2 textures; Basis Universal supercompression needs a native transcoder.
- `EffectComposer` lacks stencil-based `MaskPass` until stencil attachments are added to `MetalRenderTarget`.
- TSL/WebGPU node coverage is incremental. Nodes without a Metal lowering are documented here and are not exposed as working APIs.
- WebXR and browser DOM interaction are not applicable to native Apple apps.

## Equivalence policy

Every planned or partial Three.js surface gets one of these outcomes:

1. A Swift and Metal implementation with tests.
2. A native Apple framework equivalent with documented API mapping.
3. A documented limitation when no native equivalent exists.

Browser-only surfaces are marked not applicable only after checking that no native equivalent exists.
