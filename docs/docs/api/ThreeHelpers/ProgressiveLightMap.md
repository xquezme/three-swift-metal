---
title: "ProgressiveLightMap"
sidebar_label: "ProgressiveLightMap"
description: "Accumulates a progressive lightmap over semi-static scene objects."
---

```swift title="Declaration"
public final class ProgressiveLightMap
```

Accumulates a progressive lightmap over semi-static scene objects.

```js
const lightMap = new ProgressiveLightMap( renderer );
lightMap.addObjectsToLightMap( [ mesh, light ] );
lightMap.update( camera );
```

```swift
let lightMap = ProgressiveLightMap(renderer: renderer)
lightMap.addObjectsToLightMap([mesh, light])
lightMap.update(camera: camera)
```

## Nested Types

### Container

```swift title="Declaration"
public struct Container
```

A mesh registered for lightmap accumulation.

#### Properties

##### object

```swift title="Declaration"
public var object: Object3D
```

##### originalMaterial

```swift title="Declaration"
public var originalMaterial: Material?
```

##### originalParent

```swift title="Declaration"
public var originalParent: Object3D?
```

##### originalFrustumCulled

```swift title="Declaration"
public var originalFrustumCulled: Bool
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, res: Int = 1024)
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### res

```swift title="Declaration"
public let res: Int
```

### lightMapContainers

```swift title="Declaration"
public var lightMapContainers: [Container] = []
```

### scene

```swift title="Declaration"
public let scene = Scene()
```

### buffer1Active

```swift title="Declaration"
public var buffer1Active = false
```

### firstUpdate

```swift title="Declaration"
public var firstUpdate = true
```

### labelMesh

```swift title="Declaration"
public var labelMesh: Mesh?
```

### blurringPlane

```swift title="Declaration"
public var blurringPlane: Mesh?
```

### progressiveLightMap1

```swift title="Declaration"
public var progressiveLightMap1: MetalRenderTarget?
```

### progressiveLightMap2

```swift title="Declaration"
public var progressiveLightMap2: MetalRenderTarget?
```

### uvMat

```swift title="Declaration"
public var uvMat: ShaderMaterial?
```

### uvBoxes

```swift title="Declaration"
public var uvBoxes: [Vector4] = []
```

### blendWindow

```swift title="Declaration"
public var blendWindow: CGFloat = 100
```

## Methods

### addObjectsToLightMap

```swift title="Declaration"
public func addObjectsToLightMap(_ objects: [Object3D])
```

Registers objects and lights for progressive lightmap accumulation.

### update

```swift title="Declaration"
public func update(camera: Camera, blendWindow: CGFloat = 100, blurEdges: Bool = true)
```

Renders one accumulation step into the active lightmap target.

### showDebugLightmap

```swift title="Declaration"
public func showDebugLightmap(_ visible: Bool, position: Vector3? = nil)
```

Shows or hides a debug plane displaying the accumulated lightmap.

### dispose

```swift title="Declaration"
public func dispose()
```

Disposes render targets, debug objects, and material references.

Defined in `Sources/ThreeHelpers/Pipeline/ProgressiveLightMap.swift` and module `ThreeHelpers`.

