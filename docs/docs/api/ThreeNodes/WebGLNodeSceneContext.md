---
title: "WebGLNodeSceneContext"
sidebar_label: "WebGLNodeSceneContext"
description: "Reusable scene nodes for fog, environment, and lights."
---

```swift title="Declaration"
public final class WebGLNodeSceneContext
```

Reusable scene nodes for fog, environment, and lights.

## Initializers

### init

```swift title="Declaration"
public init(scene: Object3D, renderer: (any WebGLNodesRenderer)? = nil)
```

Creates a scene context.

## Properties

### scene

```swift title="Declaration"
public let scene: Object3D
```

The target scene.

### renderer

```swift title="Declaration"
public weak var renderer: (any WebGLNodesRenderer)?
```

The renderer adapter.

### lightsNode

```swift title="Declaration"
public let lightsNode: WebGLNodeLightsNode
```

The lights node for the scene.

### fogNode

```swift title="Declaration"
public var fogNode: WebGLNodeFogNode?
```

The fog node for the scene.

### environmentNode

```swift title="Declaration"
public var environmentNode: WebGLNodeEnvironmentNode?
```

The environment node for the scene.

### prevFog

```swift title="Declaration"
public var prevFog: AnyObject?
```

The previous scene fog object.

### prevEnvironment

```swift title="Declaration"
public var prevEnvironment: Texture?
```

The previous scene environment texture.

## Methods

### getCacheKey

```swift title="Declaration"
public func getCacheKey() -> Int
```

Returns the combined cache key for lights, environment, and fog.

### update

```swift title="Declaration"
public func update()
```

Updates the fog and environment nodes from the scene.

### getFogNode

```swift title="Declaration"
public func getFogNode() -> WebGLNodeFogNode?
```

Creates a fog node from the current scene fog.

### getEnvironmentNode

```swift title="Declaration"
public func getEnvironmentNode() -> WebGLNodeEnvironmentNode?
```

Creates an environment node from the current scene environment.

### refreshLightsFromScene

```swift title="Declaration"
public func refreshLightsFromScene()
```

Collects visible lights from the scene and assigns them to the lights node.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

