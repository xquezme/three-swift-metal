---
title: "MeshletOcclusion"
sidebar_label: "MeshletOcclusion"
description: "Occlusion data of a view: depth target, scene, and hierarchical depth levels."
---

```swift title="Declaration"
public final class MeshletOcclusion
```

Occlusion data of a view: depth target, scene, and hierarchical depth levels.

```js
const occlusion = createOcclusion( width, height );
```

```swift
let occlusion = createOcclusion(width: 128, height: 128)
```

## Properties

### maxLevels

```swift title="Declaration"
public static let maxLevels = 16
```

The maximum number of hierarchical depth levels.

### width

```swift title="Declaration"
public let width: Int
```

The width of the view in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the view in pixels.

### target

```swift title="Declaration"
public let target: RenderTarget
```

The render target holding the occlusion depth.

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene used to draw occlusion depth.

### depthTexture

```swift title="Declaration"
public let depthTexture: RenderTargetTexture
```

The depth texture of the occlusion target.

### levels

```swift title="Declaration"
public let levels: [MeshletHZBLevel]
```

The hierarchical depth levels.

### hzbLevels

```swift title="Declaration"
public let hzbLevels: [Vector4]
```

The level descriptors uploaded as a uniform array.

### hzbLevelCount

```swift title="Declaration"
public let hzbLevelCount: Int
```

The number of hierarchical depth levels.

### hzbSize

```swift title="Declaration"
public let hzbSize: Vector2
```

The view size as a two-component vector.

### hzb

```swift title="Declaration"
public private(set) var hzb: [CGFloat]
```

The hierarchical depth values in level order.

### computeNodes

```swift title="Declaration"
public let computeNodes: [MeshletHZBComputeNode]
```

The compute descriptors for each hierarchical level.

### isDisposed

```swift title="Declaration"
public private(set) var isDisposed = false
```

Whether the occlusion resources are disposed.

## Methods

### update

```swift title="Declaration"
public func update(fromDepth depth: [CGFloat])
```

Computes the hierarchical depth from a full-resolution depth image.

```js
// The compute nodes build each HZB level from the previous level.
```

```swift
occlusion.update(fromDepth: depth)
```

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the render target and depth texture.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

