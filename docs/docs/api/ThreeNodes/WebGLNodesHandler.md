---
title: "WebGLNodesHandler"
sidebar_label: "WebGLNodesHandler"
description: "A compatibility adapter that builds and updates native node materials for the Metal renderer."
---

```swift title="Declaration"
public final class WebGLNodesHandler
```

A compatibility adapter that builds and updates native node materials for the Metal renderer.

`WebGLNodesHandler` keeps the Three.js method surface and builds native `NodeShaderProgram`
values. It does not generate WebGL shader source.

```js
const handler = new WebGLNodesHandler();
handler.setRenderer( renderer );
handler.renderStart( scene, camera );
```

```swift
let handler = WebGLNodesHandler()
handler.setRenderer(renderer)
handler.renderStart(scene, camera: camera)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a handler.

## Properties

### nodeFrame

```swift title="Declaration"
public let nodeFrame: NodeFrame
```

The node frame shared by all node updates.

### renderer

```swift title="Declaration"
public private(set) var renderer: (any WebGLNodesRenderer)?
```

The renderer adapter, when a renderer is set.

### sceneContexts

```swift title="Declaration"
public private(set) var sceneContexts: [ObjectIdentifier: WebGLNodeSceneContext] = [:]
```

Scene contexts keyed by scene object identity.

### programCache

```swift title="Declaration"
public private(set) var programCache: [ObjectIdentifier: [AnyHashable: WebGLNodeCachedProgram]] = [:]
```

Cached programs keyed by material identity and program key.

### renderStack

```swift title="Declaration"
public private(set) var renderStack: [WebGLNodeRenderFrame] = []
```

The active render stack.

## Methods

### setRenderer

```swift title="Declaration"
public func setRenderer(_ renderer: AnyObject?)
```

Sets the renderer used by the handler.

The method accepts `MetalRenderer` or any object with renderer state.

### hasCompatibility

```swift title="Declaration"
public func hasCompatibility(_ name: String) -> Bool
```

Returns whether the renderer supports a compatibility feature.

### getCacheKey

```swift title="Declaration"
public func getCacheKey() -> String
```

Returns the renderer cache key or the value set by `setCacheKey(_:)`.

### setCacheKey

```swift title="Declaration"
public func setCacheKey(_ cacheKey: String?)
```

Sets a cache key override used by this handler.

### customProgramCacheKey

```swift title="Declaration"
public func customProgramCacheKey() -> String
```

Returns the combined material, scene, renderer, and object cache key.

### customProgramCacheKey (2)

```swift title="Declaration"
public func customProgramCacheKey(for material: NodeMaterial) -> String
```

Returns the combined cache key for a material.

### customProgramCacheKey (3)

```swift title="Declaration"
public func customProgramCacheKey(for material: Material) -> String
```

Returns the combined cache key for any material.

### getObjectHash

```swift title="Declaration"
public func getObjectHash(_ object: Object3D?) -> String
```

Returns the object parameter hash used by the program cache key.

### getOutputCallback

```swift title="Declaration"
public func getOutputCallback(_ outputNode: Node) -> Node
```

Returns the output node transform applied to material outputs.

### onDisposeMaterialCallback

```swift title="Declaration"
public func onDisposeMaterialCallback(_ material: Material)
```

Processes a material disposal by disposing its uniform groups and programs.

### onBeforeRenderCallback

```swift title="Declaration"
public func onBeforeRenderCallback(
    renderer: Any?,
    scene: Any?,
    camera: Any?,
    geometry: Any?,
    object: Any?,
)
```

Runs the before-render callback for a material.

### renderStart

```swift title="Declaration"
public func renderStart(scene: Object3D, camera: Object3D, targetScene: Object3D? = nil)
```

Starts a render pass for a scene and camera.

### renderStart (2)

```swift title="Declaration"
public func renderStart(_ scene: Object3D, camera: Object3D, targetScene: Object3D? = nil)
```

Starts a render pass with the Three.js argument order.

### updateLights

```swift title="Declaration"
public func updateLights(_ lights: [Object3D])
```

Sets the lights for the current render frame.

### renderEnd

```swift title="Declaration"
public func renderEnd()
```

Ends the current render pass.

### setObject

```swift title="Declaration"
public func setObject(_ object: Object3D?, material: NodeMaterial)
```

Associates an object and material with the node frame.

### setObject (2)

```swift title="Declaration"
public func setObject(_ object: Object3D?, material: Material)
```

Associates an object and material with the node frame.

### build

```swift title="Declaration"
public func build(
    material: NodeMaterial,
    object: Object3D?,
    parameters: WebGLNodeShaderParameters,
) -> NodeBuilder
```

Builds a native node material program and updates shader parameters and geometry attributes.

### build (2)

```swift title="Declaration"
public func build(
    material: Material,
    object: Object3D?,
    parameters: WebGLNodeShaderParameters,
) -> NodeBuilder?
```

Builds a material through a base material reference.

### build (3)

```swift title="Declaration"
public func build(
    material: NodeMaterial,
    object: Object3D?,
    parameters: inout WebGLNodeShaderParameters,
) -> NodeBuilder
```

Builds a native node material program using an inout parameter reference.

### updateGeometryAttributes

```swift title="Declaration"
public func updateGeometryAttributes(builder: NodeBuilder, geometry: BufferGeometry?)
```

Adds builder buffer attributes to a geometry and disposes the geometry for re-upload.

### updateShaderParameters

```swift title="Declaration"
public func updateShaderParameters(builder: NodeBuilder, parameters: WebGLNodeShaderParameters)
```

Populates native shader parameters from a builder.

### updateShaderParameters (2)

```swift title="Declaration"
public func updateShaderParameters(builder: NodeBuilder, parameters: inout WebGLNodeShaderParameters)
```

Populates native shader parameters using an inout parameter reference.

### collectUniformsGroups

```swift title="Declaration"
public func collectUniformsGroups(builder: NodeBuilder) -> [UniformsGroup]
```

Collects uniform groups for a builder.

### updateNodes

```swift title="Declaration"
public func updateNodes(_ updateNodes: [Node])
```

Updates nodes for a render pass.

### onUpdateProgram

```swift title="Declaration"
public func onUpdateProgram(
    material: NodeMaterial,
    program: AnyHashable,
    materialProperties: WebGLNodeMaterialProperties,
)
```

Processes program update state and caches the program for the material.

### onUpdateProgram (2)

```swift title="Declaration"
public func onUpdateProgram(
    material: NodeMaterial,
    program: WebGLNodeProgram,
    materialProperties: WebGLNodeMaterialProperties,
)
```

Processes a program update using a native program wrapper.

### updateRenderFrame

```swift title="Declaration"
public func updateRenderFrame()
```

Advances the render frame counter by one.

### dispose

```swift title="Declaration"
public func dispose()
```

Removes all cached programs and disposes their uniform groups.

### generateUniformsList

```swift title="Declaration"
public func generateUniformsList(program: NodeShaderProgram?, uniforms: [String: NodeUniform]) -> [String]
```

Generates the ordered list of uniform names referenced by a program.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

