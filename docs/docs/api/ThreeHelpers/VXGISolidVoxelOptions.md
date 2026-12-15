---
title: "VXGISolidVoxelOptions"
sidebar_label: "VXGISolidVoxelOptions"
description: "Options for computeSolidVoxels."
---

```swift title="Declaration"
public struct VXGISolidVoxelOptions: Sendable
```

Options for `computeSolidVoxels`.

## Properties

### boundsMin

```swift title="Declaration"
public var boundsMin: Vector3
```

### voxelSize

```swift title="Declaration"
public var voxelSize: CGFloat
```

The size of a voxel in world units.

### gridSize

```swift title="Declaration"
public var gridSize: Vector3
```

### layers

```swift title="Declaration"
public var layers: Layers
```

### exclude

```swift title="Declaration"
public var exclude: [Object3D]
```

Objects to skip.

Defined in `Sources/ThreeHelpers/Pipeline/VXGI.swift` and module `ThreeHelpers`.

