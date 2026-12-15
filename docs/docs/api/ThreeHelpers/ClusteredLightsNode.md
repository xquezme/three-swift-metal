---
title: "ClusteredLightsNode"
sidebar_label: "ClusteredLightsNode"
description: "Forward+ clustered lighting node for point and spot lights."
---

```swift title="Declaration"
public final class ClusteredLightsNode: Node
```

Forward+ clustered lighting node for point and spot lights.

The view frustum is split into screen tiles and exponential depth slices. Each
cluster stores the point and spot lights that intersect its view-space bounds.

```js
const lights = clusteredLights( 1024, 32, 24, 64 );
```

```swift
let lights = ClusteredLightsNode()
lights.setLights([pointLight, spotLight])
lights.setSize(width: 1280, height: 720)
```

## Initializers

### init

```swift title="Declaration"
public init(
    maxLights: Int = 1024,
    tileSize: Int = 32,
    zSlices: Int = 24,
    maxLightsPerCluster: Int = 64,
    surfaceNormal: Node? = nil,
    surfacePosition: Node? = nil,
)
```

Creates a clustered lights node.

- Parameters:
  - maxLights: Maximum number of point and spot lights.
  - tileSize: Screen tile size in pixels.
  - zSlices: Number of exponential depth slices.
  - maxLightsPerCluster: Per-cluster light list capacity.
  - surfaceNormal: The shaded normal. Defaults to the view-space normal.
  - surfacePosition: The shaded position. Defaults to the view-space position.

## Properties

### type

```swift title="Declaration"
public static let type = "ClusteredLightsNode"
```

The Three.js node type name.

### isClusteredLightsNode

```swift title="Declaration"
public var isClusteredLightsNode: Bool
```

Whether this object is a clustered lights node.

### maxLights

```swift title="Declaration"
public var maxLights: Int
```

Maximum number of clustered point and spot lights.

### tileSize

```swift title="Declaration"
public var tileSize: Int
```

Screen tile size in pixels.

### zSlices

```swift title="Declaration"
public var zSlices: Int
```

Number of exponential depth slices.

### maxLightsPerCluster

```swift title="Declaration"
public var maxLightsPerCluster: Int
```

Per-cluster light list capacity.

### surfaceNormal

```swift title="Declaration"
public var surfaceNormal: Node
```

The shaded surface normal node.

### surfacePosition

```swift title="Declaration"
public var surfacePosition: Node
```

The shaded surface position node.

### camera

```swift title="Declaration"
public var camera: Camera?
```

The camera used for view-space light data.

### gridDimensions

```swift title="Declaration"
public private(set) var gridDimensions: Vector2 = Vector2()
```

The fitted grid dimensions.

### bufferSize

```swift title="Declaration"
public private(set) var bufferSize: Vector2 = Vector2()
```

The fitted buffer size.

### clusterCount

```swift title="Declaration"
public private(set) var clusterCount: Int = 0
```

The number of clusters in the current grid.

### lightCount

```swift title="Declaration"
public private(set) var lightCount: Int = 0
```

The number of active clustered lights.

### cameraNear

```swift title="Declaration"
public private(set) var cameraNear: CGFloat = 0.1
```

The camera near plane used by the grid.

### cameraFar

```swift title="Declaration"
public private(set) var cameraFar: CGFloat = 100
```

The camera far plane used by the grid.

### clusteredLights

```swift title="Declaration"
public private(set) var clusteredLights: [Light] = []
```

Lights assigned to clustered shading.

### materialLights

```swift title="Declaration"
public private(set) var materialLights: [Light] = []
```

Lights that stay on the default per-light path.

### lightsTexture

```swift title="Declaration"
public private(set) var lightsTexture: DataTexture
```

The light data texture with four rows per light.

### zSliceRangesTexture

```swift title="Declaration"
public private(set) var zSliceRangesTexture: DataTexture
```

The per-slice light range texture.

### clusterLightIndexTexture

```swift title="Declaration"
public private(set) var clusterLightIndexTexture: DataTexture
```

The per-cluster light index texture.

## Methods

### setLights

```swift title="Declaration"
public func setLights(_ lights: [Light]) -> Self
```

Configures the node with scene lights.

Point and spot lights without shadows or projected maps are clustered. All
other lights stay on the default per-light path.

```js
clustered.setLights( lights );
```

```swift
clustered.setLights([pointLight, spotLight])
```

### getBuiltinLights

```swift title="Declaration"
public func getBuiltinLights() -> [Light]
```

Returns the lights that are not clustered.

```js
const builtin = clustered.getBuiltinLights();
```

```swift
let builtin = clustered.getBuiltinLights()
```

### setSize

```swift title="Declaration"
public func setSize(width: CGFloat, height: CGFloat) -> Self
```

Sets the cluster grid size from a framebuffer size.

```js
clustered.setSize( 1280, 720 );
```

```swift
clustered.setSize(width: 1280, height: 720)
```

### updateSize

```swift title="Declaration"
public func updateSize()
```

Refits the grid to the last buffer size.

```js
clustered.updateSize();
```

```swift
clustered.updateSize()
```

### updateLightsData

```swift title="Declaration"
public func updateLightsData(
    camera: Camera? = nil,
    near: CGFloat? = nil,
    far: CGFloat? = nil,
) -> Self
```

Updates light data, slice ranges and cluster assignments for a camera.

```js
clustered.updateBefore( frame );
```

```swift
clustered.updateLightsData(camera: camera)
```

### getLightData

```swift title="Declaration"
public func getLightData(index: Int, row: Int) -> Vector4
```

Returns the light data vector at a row and light index.

```js
const position = clustered.lightsTexture.image.data;
```

```swift
let position = clustered.getLightData(index: 0, row: 0)
```

### getZSliceRange

```swift title="Declaration"
public func getZSliceRange(slice: Int) -> (start: Int, end: Int)
```

Returns the sorted range of lights for a depth slice.

```js
const range = clustered._zSliceRangesData;
```

```swift
let range = clustered.getZSliceRange(slice: 0)
```

### getClusterLightIndex

```swift title="Declaration"
public func getClusterLightIndex(clusterIndex: Int, slot: Int) -> Int
```

Returns a stored light index for a cluster slot.

```js
const lightIndex = lightIndexes.element( cluster ).element( slot );
```

```swift
let lightIndex = clustered.getClusterLightIndex(clusterIndex: 0, slot: 0)
```

### getClusterLightCount

```swift title="Declaration"
public func getClusterLightCount(clusterIndex: Int) -> Int
```

Returns the number of lights assigned to a cluster.

```js
const count = lightIndexes.element( cluster ).length;
```

```swift
let count = clustered.getClusterLightCount(clusterIndex: 0)
```

### getClusterLightCount (2)

```swift title="Declaration"
public func getClusterLightCount() -> Node
```

Returns a node with the light count of the fragment's cluster.

```js
const count = clustered.getClusterLightCount( int( -1 ) );
```

```swift
let count = clustered.getClusterLightCount()
```

### getClusterLightCount (3)

```swift title="Declaration"
public func getClusterLightCount(zSlice: Node) -> Node
```

Returns a node with the light count of a depth slice.

A negative slice selects the fragment's own cluster.

```js
const count = clustered.getClusterLightCount( zSlice );
```

```swift
let count = clustered.getClusterLightCount(zSlice: zSliceNode)
```

### getClusterLightCount (4)

```swift title="Declaration"
public func getClusterLightCount(zSlice: Int) -> Node
```

Returns a node with the light count of a fixed depth slice.

```js
const count = clustered.getClusterLightCount( 2 );
```

```swift
let count = clustered.getClusterLightCount(zSlice: 2)
```

### makeShadingNode

```swift title="Declaration"
public func makeShadingNode(normal: Node? = nil, position: Node? = nil) -> Node
```

Returns a node that evaluates the clustered light contribution.

```js
const lighting = clustered;
material.colorNode = albedo.mul( lighting );
```

```swift
let lighting = clustered.makeShadingNode()
material.colorNode = albedo.mul(lighting)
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

### updateBefore

```swift title="Declaration"
override public func updateBefore(_ frame: NodeFrame)
```

### disposeResources

```swift title="Declaration"
public func disposeResources()
```

Releases the GPU textures owned by this node.

```js
clustered.dispose();
```

```swift
clustered.disposeResources()
```

Defined in `Sources/ThreeHelpers/Lights/ClusteredLightsNode.swift` and module `ThreeHelpers`.

