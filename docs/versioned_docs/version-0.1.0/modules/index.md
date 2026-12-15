---
title: Modules
sidebar_label: Modules
description: SwiftPM library targets in ThreeSwift.
sidebar_position: 1
---

Each module is a SwiftPM library product. Import one module for a small dependency set, or import `ThreeSwift` for all stable modules.

| Target | Use | Depends on |
| --- | --- | --- |
| `ThreeMath` | Vectors, matrices, quaternions, colors, bounds, rays, curve math, `MathUtils` | — |
| `ThreeCore` | `EventDispatcher`, `Object3D`, `BufferAttribute`, `Clock`, `Layers`, `Raycaster`, render target descriptors, loader base types | ThreeMath |
| `ThreeTextures` | `Texture` types and image sources | ThreeCore |
| `ThreeMaterials` | `Material` and built-in materials | ThreeCore, ThreeTextures |
| `ThreeNodes` | Node material graph and TSL authoring | ThreeCore, ThreeTextures, ThreeMaterials, ThreeGeometries |
| `ThreeCurves` | Curves, paths, shapes | ThreeMath |
| `ThreeGeometries` | `BufferGeometry`, built-in geometries, earcut, shape utilities | ThreeCore, ThreeMath, ThreeCurves |
| `ThreeObjects` | Meshes, lines, points, sprites, cameras, lights, scenes, helpers | ThreeCore, ThreeMath, ThreeTextures, ThreeMaterials, ThreeGeometries |
| `ThreeAnimation` | Keyframe tracks, mixers, property binding | ThreeObjects |
| `ThreeAudio` | AVFoundation audio | ThreeObjects |
| `ThreeHelpers` | Axes, grids, bounds, light, camera, and skeleton helpers | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeTextures |
| `ThreeControls` | Orbit, transform, arcball, drag, and pointer lock controls | ThreeCore, ThreeObjects |
| `ThreeRenderMetal` | Metal renderer, MSL shader library, shadow maps, render targets, PMREM, SwiftUI host | ThreeObjects, ThreeAnimation, ThreeShaderTranspiler, ThreeNodes |
| `ThreeShaderTranspiler` | GLSL ES 3.00 subset to MSL translator | — |
| `ThreeCodecs` | Inflate, zstd, Meshopt, KTX2, Draco, Basis decoders, MikkTSpace | — |
| `ThreeLoaders` | File and format loaders | ThreeObjects, ThreeAnimation, ThreeGeometries, ThreeTextures, ThreeCodecs |
| `ThreeExporters` | Geometry, scene, and asset exporters | ThreeObjects, ThreeGeometries |
| `ThreePostprocessing` | Effect composer and passes | ThreeRenderMetal, ThreeObjects, ThreeShaderTranspiler |
| `ThreeDSL` | Optional result-builder scene builder | ThreeObjects, ThreeGeometries, ThreeMaterials, ThreeCurves, ThreeTextures |
| `ThreeSwift` | Umbrella re-exports and migration typealiases | All stable modules |
| `ThreeObjC` | Objective-C facade for scenes, geometry, materials, lights, Metal host, and offscreen rendering | ThreeSwift |

Each module page lists the public types and limits. The API reference lists all public declarations.
