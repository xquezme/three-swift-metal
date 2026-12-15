---
title: "SceneUtils"
sidebar_label: "SceneUtils"
description: "Helper functions for scene graph and instanced mesh utilities."
---

```swift title="Declaration"
public enum SceneUtils
```

Helper functions for scene graph and instanced mesh utilities.

```js
const group = SceneUtils.createMultiMaterialObject( geometry, materials );
```

```swift
let group = SceneUtils.createMultiMaterialObject(geometry, materials)
```

## Methods

### createMultiMaterialObject

```swift title="Declaration"
public static func createMultiMaterialObject(
    _ geometry: BufferGeometry,
    _ materials: [Material],
) -> Group
```

Creates a group with one mesh per material.

### createMeshesFromInstancedMesh

```swift title="Declaration"
public static func createMeshesFromInstancedMesh(_ instancedMesh: InstancedMesh) -> Group
```

Creates one mesh per instanced mesh entry.

### createMeshesFromMultiMaterialMesh

```swift title="Declaration"
public static func createMeshesFromMultiMaterialMesh(_ mesh: Mesh) -> Object3D
```

Creates a mesh for each geometry group of a multi-material mesh.

### reduceVertices

```swift title="Declaration"
public static func reduceVertices(
    _ object: Object3D,
    initialValue: CGFloat,
    _ reduce: (CGFloat, Vector3) -> CGFloat,
) -> CGFloat
```

Reduces visible vertex positions in world space.

### sortInstancedMesh

```swift title="Declaration"
public static func sortInstancedMesh(
    _ mesh: InstancedMesh,
    _ compare: (Int, Int) -> Bool,
)
```

Sorts instances by a custom comparison.

### traverseGenerator

```swift title="Declaration"
public static func traverseGenerator(_ object: Object3D) -> [Object3D]
```

Returns objects in depth-first order.

### traverseVisibleGenerator

```swift title="Declaration"
public static func traverseVisibleGenerator(_ object: Object3D) -> [Object3D]
```

Returns visible objects in depth-first order.

### traverseAncestorsGenerator

```swift title="Declaration"
public static func traverseAncestorsGenerator(_ object: Object3D) -> [Object3D]
```

Returns ancestor objects from parent to root.

Defined in `Sources/ThreeHelpers/Utilities/SceneUtils.swift` and module `ThreeHelpers`.

