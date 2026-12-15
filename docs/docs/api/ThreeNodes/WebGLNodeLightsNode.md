---
title: "WebGLNodeLightsNode"
sidebar_label: "WebGLNodeLightsNode"
description: "A native lights node that packs visible lights into uniform nodes and shading expressions."
---

```swift title="Declaration"
public final class WebGLNodeLightsNode: Node
```

A native lights node that packs visible lights into uniform nodes and shading expressions.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty lights node.

## Properties

### lights

```swift title="Declaration"
public private(set) var lights: [WebGLNodeLightInfo] = []
```

The current lights.

### shadowNodes

```swift title="Declaration"
public private(set) var shadowNodes: [WebGLNodeShadowNode] = []
```

The shadow nodes for shadow-casting lights.

### ambientColorUniform

```swift title="Declaration"
public let ambientColorUniform: UniformNode
```

The ambient light color uniform.

### uniformNodes

```swift title="Declaration"
public private(set) var uniformNodes: [UniformNode] = []
```

All per-light uniform nodes.

### ambientLights

```swift title="Declaration"
public var ambientLights: [WebGLNodeLightInfo]
```

Ambient lights in the current list.

### directionalLights

```swift title="Declaration"
public var directionalLights: [WebGLNodeLightInfo]
```

Directional lights in the current list.

### pointLights

```swift title="Declaration"
public var pointLights: [WebGLNodeLightInfo]
```

Point lights in the current list.

### spotLights

```swift title="Declaration"
public var spotLights: [WebGLNodeLightInfo]
```

Spot lights in the current list.

### hemisphereLights

```swift title="Declaration"
public var hemisphereLights: [WebGLNodeLightInfo]
```

Hemisphere lights in the current list.

## Methods

### setLights

```swift title="Declaration"
public func setLights(_ lights: [Object3D])
```

Replaces the light list and updates uniform values and cache key state.

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

