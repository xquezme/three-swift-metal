---
title: "VXGINode"
sidebar_label: "VXGINode"
description: "Voxel-based global illumination with approximate voxel cone tracing."
---

```swift title="Declaration"
public final class VXGINode
```

Voxel-based global illumination with approximate voxel cone tracing.

The native implementation evaluates the volume on the CPU. Call `updateBefore` or
`volume.update` before sampling with `evaluate`.

```js
const node = vxgi( depthNode, normalNode, scene, camera, 128 );
```

```swift
let node = vxgi(depthNode, normalNode, scene, camera, 128)
```

## Initializers

### init

```swift title="Declaration"
public init(
    depthNode: Node?,
    normalNode: Node?,
    scene: Scene,
    camera: Camera,
    resolution: Int = 128,
)
```

Creates a voxel GI node.

### init (2)

```swift title="Declaration"
public convenience init(
    _ depthNode: Node?,
    _ normalNode: Node?,
    _ scene: Scene,
    _ camera: Camera,
    _ resolution: Int = 128,
)
```

Creates a voxel GI node.

## Properties

### type

```swift title="Declaration"
public static let type = "VXGINode"
```

The Three.js node type name.

### type (2)

```swift title="Declaration"
public var type: String
```

The node type name.

### isNode

```swift title="Declaration"
public var isNode: Bool
```

Whether this object is a node.

### depthNode

```swift title="Declaration"
public var depthNode: Node?
```

The depth texture node that represents the scene depth.

### normalNode

```swift title="Declaration"
public var normalNode: Node?
```

The normal texture node that represents view-space normals.

### scene

```swift title="Declaration"
public var scene: Scene
```

The scene to voxelize.

### camera

```swift title="Declaration"
public var camera: Camera
```

The camera the scene is rendered with.

### volume

```swift title="Declaration"
public var volume: VXGIVolume
```

The voxel volume.

### coneCount

```swift title="Declaration"
public var coneCount: Int
```

Number of cones traced per pixel.

### coneAngle

```swift title="Declaration"
public var coneAngle: CGFloat
```

Aperture of the diffuse cones in degrees.

### giIntensity

```swift title="Declaration"
public var giIntensity: CGFloat
```

Intensity of the indirect diffuse irradiance.

### aoIntensity

```swift title="Declaration"
public var aoIntensity: CGFloat
```

Power applied to AO.

### aoMinVisibility

```swift title="Declaration"
public var aoMinVisibility: CGFloat
```

The darkest AO visibility value.

### aoDistance

```swift title="Declaration"
public var aoDistance: CGFloat
```

Occluder distance where AO falls to half.

### normalOffset

```swift title="Declaration"
public var normalOffset: CGFloat
```

Offset of cone origins along the surface normal in voxels.

### debug

```swift title="Declaration"
public var debug: Int
```

Debug visualization mode.

### debugLevel

```swift title="Declaration"
public var debugLevel: CGFloat
```

Mip level shown by the debug visualization.

### useTemporalFiltering

```swift title="Declaration"
public var useTemporalFiltering: Bool
```

Whether temporal filtering is active.

### updateBeforeType

```swift title="Declaration"
public var updateBeforeType: NodeUpdateType = .frame
```

When the node updates.

### outputSize

```swift title="Declaration"
public private(set) var outputSize: Vector2
```

The output size set by `setSize`.

### frame

```swift title="Declaration"
public private(set) var frame: Int
```

The current temporal frame within the temporal cycle.

### bounces

```swift title="Declaration"
public var bounces: Int
```

Number of cached indirect bounces.

### directionalRadiance

```swift title="Declaration"
public var directionalRadiance: Bool
```

Whether the coarser radiance levels are filtered directionally.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Set to `true` to re-voxelize the scene in the next frame.

### lightingNeedsUpdate

```swift title="Declaration"
public var lightingNeedsUpdate: Bool
```

Set to `true` to re-inject lighting in the next frame.

## Methods

### getAONode

```swift title="Declaration"
public func getAONode() -> VXGIPassTextureNode
```

Returns the AO result node.

### getGINode

```swift title="Declaration"
public func getGINode() -> VXGIPassTextureNode
```

Returns the GI result node.

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int)
```

Sets the output size of the effect.

### setSize (2)

```swift title="Declaration"
public func setSize(width: Int, height: Int)
```

Sets the output size of the effect.

### updateBefore

```swift title="Declaration"
public func updateBefore(_ frame: NodeFrame)
```

Updates the volume before a frame.

### setup

```swift title="Declaration"
public func setup(_ builder: NodeBuilder) -> Node?
```

Builds the AO node for a node material.

### evaluate

```swift title="Declaration"
public func evaluate(
    _ position: Vector3,
    _ normal: Vector3,
    sample: CGFloat = 0,
    screenCoordinate: Vector2? = nil,
) -> VXGISample
```

Evaluates the GI and AO sample at a world position and normal.

### evaluate (2)

```swift title="Declaration"
public func evaluate(
    position: Vector3,
    normal: Vector3,
    sample: CGFloat = 0,
    screenCoordinate: Vector2? = nil,
) -> VXGISample
```

Evaluates the GI and AO sample at a world position and normal.

### dispose

```swift title="Declaration"
public func dispose()
```

Frees the internal volume resources.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

