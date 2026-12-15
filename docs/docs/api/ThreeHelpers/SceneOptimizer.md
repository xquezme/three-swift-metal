---
title: "SceneOptimizer"
sidebar_label: "SceneOptimizer"
description: "Converts individual scene meshes into BatchedMesh or InstancedMesh instances."
---

```swift title="Declaration"
public final class SceneOptimizer
```

Converts individual scene meshes into `BatchedMesh` or `InstancedMesh` instances.

```js
const optimizer = new SceneOptimizer( scene );
optimizer.toBatchedMesh();
```

```swift
let optimizer = SceneOptimizer(scene)
optimizer.toBatchedMesh()
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Options for scene optimization.

#### Properties

##### debug

```swift title="Declaration"
public var debug: Bool
```

Whether to log optimization statistics.

## Initializers

### init

```swift title="Declaration"
public init(_ scene: Scene, options: Options = Options())
```

## Properties

### scene

```swift title="Declaration"
public let scene: Scene
```

The scene to optimize.

### debug

```swift title="Declaration"
public var debug: Bool
```

Whether to log optimization statistics.

## Methods

### removeEmptyNodes

```swift title="Declaration"
public func removeEmptyNodes(_ object: Object3D)
```

Removes empty `Group` and `Object3D` descendants.

### disposeMeshes

```swift title="Declaration"
public func disposeMeshes(_ meshesToRemove: [Mesh])
```

Removes meshes from the scene and disposes their geometries and materials.

### toBatchedMesh

```swift title="Declaration"
public func toBatchedMesh() -> Scene
```

Batches compatible scene meshes into `BatchedMesh` instances.

### toInstancingMesh

```swift title="Declaration"
public func toInstancingMesh() throws -> Scene
```

Performs auto-instancing by grouping meshes that share geometry and material.

The method adds an `InstancedMesh` for each compatible group, writes the
world transform and color of each mesh as an instance value, and removes
the original meshes.

- Returns: The optimized scene.

Defined in `Sources/ThreeHelpers/Pipeline/SceneOptimizer.swift` and module `ThreeHelpers`.

