---
title: "VXGIVolume"
sidebar_label: "VXGIVolume"
description: "Holds the voxel representation of a scene for voxel cone tracing."
---

```swift title="Declaration"
public final class VXGIVolume
```

Holds the voxel representation of a scene for voxel cone tracing.

The volume stores an anisotropic opacity mip chain, a direct radiance level, and a
radiance mip chain with cached indirect bounces. The native implementation runs the
voxelization, filtering, light injection, and bounce passes on the CPU.

```js
const volume = new VXGIVolume( 128 );
volume.update( renderer, scene );
```

```swift
let volume = VXGIVolume(resolution: 128)
volume.update(renderer, scene)
```

## Initializers

### init

```swift title="Declaration"
public init(resolution: Int = 128)
```

Creates a new volume.

### init (2)

```swift title="Declaration"
public convenience init(_ resolution: Int)
```

Creates a new volume.

## Properties

### resolution

```swift title="Declaration"
public var resolution: Int
```

Number of voxels along the longest axis of the bounds.

### bounds

```swift title="Declaration"
public var bounds: Box3
```

The requested world-space bounds. If empty, the bounds are computed from the scene.

### worldBounds

```swift title="Declaration"
public private(set) var worldBounds: Box3
```

The effective world-space bounds of the voxel grid.

### layers

```swift title="Declaration"
public var layers: Layers
```

Only meshes that pass this layer test are voxelized.

### bounces

```swift title="Declaration"
public var bounces: Int
```

Number of cached indirect bounces stored in the volume.

### minOpacity

```swift title="Declaration"
public var minOpacity: CGFloat
```

Triangles with a lower opacity are not voxelized.

### directionalRadiance

```swift title="Declaration"
public var directionalRadiance: Bool
```

Whether coarser radiance levels are filtered directionally.

### maxLights

```swift title="Declaration"
public var maxLights: Int
```

Maximum number of lights injected into the volume.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Set to `true` to re-voxelize the scene in the next update.

### lightingNeedsUpdate

```swift title="Declaration"
public var lightingNeedsUpdate: Bool
```

Set to `true` to re-inject lighting in the next update.

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat
```

Maximum cone length in world units. `0` means unbounded.

### stepScale

```swift title="Declaration"
public var stepScale: CGFloat
```

Step size relative to the texel size of the sampled mip level.

### shadowConeAngle

```swift title="Declaration"
public var shadowConeAngle: CGFloat
```

Aperture in degrees of visibility cones traced towards lights.

### bounceConeAngle

```swift title="Declaration"
public var bounceConeAngle: CGFloat
```

Aperture in degrees of the cones used for cached bounces.

### boundsMinNode

```swift title="Declaration"
public var boundsMinNode: Vector3
```

The minimum corner of the volume.

### volumeSizeNode

```swift title="Declaration"
public var volumeSizeNode: Vector3
```

The size of the volume.

### voxelSizeNode

```swift title="Declaration"
public var voxelSizeNode: CGFloat
```

The size of a voxel.

### maxLevelNode

```swift title="Declaration"
public var maxLevelNode: CGFloat
```

The highest valid mip level of the voxel textures.

### opacityNode

```swift title="Declaration"
public let opacityNode: VXGITexture3D
```

The per-axis opacity and occupancy mip chain.

### radianceNode

```swift title="Declaration"
public let radianceNode: VXGITexture3D
```

The premultiplied radiance mip chain.

### directionalNode

```swift title="Declaration"
public let directionalNode: VXGITexture3D
```

The directional radiance texture for the coarser levels.

### directionalWidthNode

```swift title="Declaration"
public var directionalWidthNode: CGFloat
```

The width of one direction block of the directional texture in texels.

### traceDistanceNode

```swift title="Declaration"
public var traceDistanceNode: CGFloat
```

The effective maximum cone length in world units.

### gridSize

```swift title="Declaration"
public private(set) var gridSize: Vector3 = Vector3()
```

The voxel grid dimensions.

### levels

```swift title="Declaration"
public private(set) var levels: Int = 1
```

The number of mip levels.

### voxelCount

```swift title="Declaration"
public private(set) var voxelCount: Int = 0
```

The total number of voxels at level zero.

### isAllocated

```swift title="Declaration"
public private(set) var isAllocated: Bool = false
```

Whether the grid resources are allocated.

### triangleCount

```swift title="Declaration"
public private(set) var triangleCount: Int = 0
```

The number of collected triangle records.

### triangleData

```swift title="Declaration"
public private(set) var triangleData: [CGFloat] = []
```

The collected triangle records.

### occupancy

```swift title="Declaration"
public private(set) var occupancy: [UInt32] = []
```

The 2x2x2 sub-voxel occupancy bits of every voxel.

### triangleIds

```swift title="Declaration"
public private(set) var triangleIds: [UInt32] = []
```

The triangle identifier of every occupied voxel.

### solidVoxels

```swift title="Declaration"
public private(set) var solidVoxels: [UInt8] = []
```

The solid interior sub-voxel bits.

## Methods

### update

```swift title="Declaration"
public func update(_ renderer: MetalRenderer, _ scene: Scene)
```

Updates the volume. Voxelizes the scene when needed and injects lighting when needed.

```js
volume.update( renderer, scene );
```

```swift
volume.update(renderer, scene)
```

### update (2)

```swift title="Declaration"
public func update(renderer: MetalRenderer, scene: Scene)
```

Updates the volume. Voxelizes the scene when needed and injects lighting when needed.

### update (3)

```swift title="Declaration"
public func update(_ scene: Scene)
```

Updates the volume without a renderer.

### update (4)

```swift title="Declaration"
public func update(scene: Scene)
```

Updates the volume without a renderer.

### dispose

```swift title="Declaration"
public func dispose()
```

Frees the internal voxel data.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

