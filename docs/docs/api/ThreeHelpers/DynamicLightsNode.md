---
title: "DynamicLightsNode"
sidebar_label: "DynamicLightsNode"
description: "Batches analytic scene lights into a single node graph."
---

```swift title="Declaration"
public final class DynamicLightsNode: Node
```

Batches analytic scene lights into a single node graph.

The node sums ambient, hemisphere and directional irradiance, then adds point and
spot lighting. Unsupported lights, shadow casters and projected spot lights remain
available through `builtinLights`.

```js
const lights = dynamicLights( { maxPointLights: 8 } );
material.colorNode = lights;
```

```swift
let lights = DynamicLightsNode(options: .init(maxPointLights: 8))
lights.setLights([directionalLight, pointLight])
material.colorNode = albedo.mul(lights)
```

## Nested Types

### Space

```swift title="Declaration"
public enum Space: String, Sendable, CaseIterable
```

The coordinate space used for light positions and directions.

#### Enumeration Cases

##### world

```swift title="Declaration"
case world
```

World space.

##### view

```swift title="Declaration"
case view
```

Camera view space.

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Limits for batched light slots.

#### Properties

##### maxDirectionalLights

```swift title="Declaration"
public var maxDirectionalLights: Int
```

Maximum batched directional lights.

##### maxPointLights

```swift title="Declaration"
public var maxPointLights: Int
```

Maximum batched point lights.

##### maxSpotLights

```swift title="Declaration"
public var maxSpotLights: Int
```

Maximum batched spot lights.

##### maxHemisphereLights

```swift title="Declaration"
public var maxHemisphereLights: Int
```

Maximum batched hemisphere lights.

## Initializers

### init

```swift title="Declaration"
public init(
    options: Options = Options(),
    surfacePosition: Node? = nil,
    surfaceNormal: Node? = nil,
    space: Space = .world,
)
```

Creates a dynamic lights node.

- Parameters:
  - options: The per-type light limits.
  - surfacePosition: The shaded surface position. Defaults to world or view position.
  - surfaceNormal: The shaded surface normal. Defaults to world or view normal.
  - space: The coordinate space used by the light data.

## Properties

### type

```swift title="Declaration"
public static let type = "DynamicLightsNode"
```

The Three.js node type name.

### maxDirectionalLights

```swift title="Declaration"
public var maxDirectionalLights: Int
```

Maximum batched directional lights.

### maxPointLights

```swift title="Declaration"
public var maxPointLights: Int
```

Maximum batched point lights.

### maxSpotLights

```swift title="Declaration"
public var maxSpotLights: Int
```

Maximum batched spot lights.

### maxHemisphereLights

```swift title="Declaration"
public var maxHemisphereLights: Int
```

Maximum batched hemisphere lights.

### space

```swift title="Declaration"
public let space: Space
```

The coordinate space for light data.

### surfacePosition

```swift title="Declaration"
public var surfacePosition: Node
```

The surface position node.

### surfaceNormal

```swift title="Declaration"
public var surfaceNormal: Node
```

The surface normal node.

### camera

```swift title="Declaration"
public var camera: Camera?
```

The camera used to update view-space lighting.

### lights

```swift title="Declaration"
public private(set) var lights: [Light] = []
```

The configured lights.

### builtinLights

```swift title="Declaration"
public private(set) var builtinLights: [Light] = []
```

Lights that stay on the default per-light path.

### hasLights

```swift title="Declaration"
public var hasLights: Bool
```

Whether at least one light is configured.

## Methods

### setLights

```swift title="Declaration"
public func setLights(_ lights: [Light]) -> Self
```

Configures the batch with scene lights.

```js
lightsNode.setLights( [ directionalLight, pointLight ] );
```

```swift
lightsNode.setLights([directionalLight, pointLight])
```

### getBuiltinLights

```swift title="Declaration"
public func getBuiltinLights() -> [Light]
```

Returns the lights that stay on the default per-light path.

```js
const builtin = lightsNode.getBuiltinLights();
```

```swift
let builtin = lightsNode.getBuiltinLights()
```

### update

```swift title="Declaration"
public func update(camera: Camera? = nil)
```

Updates uniform data from the configured lights.

```js
lightsNode.updateBefore( frame );
```

```swift
lightsNode.update(camera: camera)
```

### update (2)

```swift title="Declaration"
override public func update(_ frame: NodeFrame)
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeHelpers/Lights/DynamicLightsNode.swift` and module `ThreeHelpers`.

