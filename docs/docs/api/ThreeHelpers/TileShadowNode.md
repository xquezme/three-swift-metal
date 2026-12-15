---
title: "TileShadowNode"
sidebar_label: "TileShadowNode"
description: "Splits one light shadow map into multiple tiles."
---

```swift title="Declaration"
public final class TileShadowNode: Node
```

Splits one light shadow map into multiple tiles.

Each tile has its own light, shadow camera and projection bounds. The node builds
tiled shadow coordinates and samples a depth texture supplied as explicit data.

```js
const tileShadow = new TileShadowNode( light, { tilesX: 2, tilesY: 2 } );
```

```swift
let tileShadow = TileShadowNode(light: light)
tileShadow.initialize(parent: scene)
```

## Initializers

### init

```swift title="Declaration"
public init(light: Light, options: TileShadowNodeOptions = TileShadowNodeOptions())
```

Creates a tiled shadow node.

```js
const node = new TileShadowNode( light, { tilesX: 2, tilesY: 2 } );
```

```swift
let node = TileShadowNode(light: light)
```

## Properties

### type

```swift title="Declaration"
public static let type = "TileShadowNode"
```

The Three.js node type name.

### originalLight

```swift title="Declaration"
public let originalLight: Light
```

The original light source.

### config

```swift title="Declaration"
public var config: TileShadowNodeConfig
```

The resolved tile configuration.

### debug

```swift title="Declaration"
public var debug: Bool
```

Whether debug mode is enabled.

### shadowSize

```swift title="Declaration"
public var shadowSize: TileShadowBounds
```

The source shadow camera bounds.

### initialLightDirection

```swift title="Declaration"
public var initialLightDirection: Vector3
```

The initial light direction.

### tiles

```swift title="Declaration"
public var tiles: [TileShadowTile]
```

The tile subdivisions.

### lights

```swift title="Declaration"
public private(set) var lights: [DirectionalLight] = []
```

The generated tile lights.

### shadowNodes

```swift title="Declaration"
public private(set) var shadowNodes: [TileShadowEntry] = []
```

The generated tile entries.

### depthTexture

```swift title="Declaration"
public var depthTexture: DepthTexture?
```

The tiled shadow depth texture.

### shadowTexture

```swift title="Declaration"
public var shadowTexture: Texture?
```

An explicit shadow texture for node sampling.

### shadowMapNode

```swift title="Declaration"
public var shadowMapNode: Node?
```

The generated shadow sampling node.

### isInitialized

```swift title="Declaration"
public private(set) var isInitialized = false
```

Whether the tile lights and cameras are initialized.

## Methods

### generateTiles

```swift title="Declaration"
public func generateTiles(_ tilesX: Int, _ tilesY: Int) -> [TileShadowTile]
```

Generates tile subdivisions for a tile grid.

```js
const tiles = node.generateTiles( 2, 2 );
```

```swift
let tiles = node.generateTiles(2, 2)
```

### updateLightDirection

```swift title="Declaration"
public func updateLightDirection()
```

Updates the initial light direction from the light and target positions.

```js
node.updateLightDirection();
```

```swift
node.updateLightDirection()
```

### initialize

```swift title="Declaration"
public func initialize(parent: Object3D? = nil)
```

Creates the tile lights, shadows and cameras.

```js
node.init( builder );
```

```swift
node.initialize(parent: scene)
```

### update

```swift title="Declaration"
public func update()
```

Updates tile transforms and shadow camera projections.

```js
node.update();
```

```swift
node.update()
```

### setupShadowCoord

```swift title="Declaration"
public func setupShadowCoord(
    worldPosition: Node? = nil,
    worldNormal: Node? = nil,
) -> TileShadowCoordNodes
```

Builds node data for the tiled shadow coordinate lookup.

```js
const coords = node.setup( builder );
```

```swift
let coords = node.setupShadowCoord()
```

### makeShadowNode

```swift title="Declaration"
public func makeShadowNode(texture: Texture? = nil) -> Node
```

Builds a node that samples a tiled shadow depth texture.

```js
const shadow = node.setup( builder );
```

```swift
let shadow = node.makeShadowNode(texture: depthTexture)
```

### setup

```swift title="Declaration"
public func setup(builder: NodeBuilder? = nil) -> Node
```

Builds the tiled shadow sampling node.

```js
const shadow = node.setup( builder );
```

```swift
let shadow = node.setup()
```

### makeRenderPlan

```swift title="Declaration"
public func makeRenderPlan(scene: Scene, camera: Camera) -> [TileShadowRenderItem]
```

Builds per-tile render items with current transforms and camera layers.

```js
node.updateShadow( frame );
```

```swift
let items = node.makeRenderPlan(scene: scene, camera: camera)
```

### updateBefore

```swift title="Declaration"
override public func updateBefore(_ frame: NodeFrame)
```

### disposeLightsAndNodes

```swift title="Declaration"
public func disposeLightsAndNodes()
```

Removes tile lights and releases the depth texture.

```js
node.disposeLightsAndNodes();
```

```swift
node.disposeLightsAndNodes()
```

### disposeResources

```swift title="Declaration"
public func disposeResources()
```

Releases tile resources.

```js
node.dispose();
```

```swift
node.disposeResources()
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

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNode.swift` and module `ThreeHelpers`.

