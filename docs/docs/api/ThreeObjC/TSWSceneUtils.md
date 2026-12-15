---
title: "TSWSceneUtils"
sidebar_label: "TSWSceneUtils"
description: "Public class TSWSceneUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSceneUtils: NSObject
```

## Methods

### createMultiMaterialObject

```swift title="Declaration"
@objc(createMultiMaterialObject:materials:) public static func createMultiMaterialObject(
    _ geometry: TSWGeometry,
    materials: [TSWMaterial],
) -> TSWObject3D
```

### createMeshesFromInstancedMesh

```swift title="Declaration"
@objc(createMeshesFromInstancedMesh:) public static func createMeshesFromInstancedMesh(
    _ mesh: TSWInstancedMesh
) -> TSWGroup
```

### createMeshesFromMultiMaterialMesh

```swift title="Declaration"
@objc(createMeshesFromMultiMaterialMesh:) public static func createMeshesFromMultiMaterialMesh(
    _ mesh: TSWMesh
) -> TSWObject3D
```

### traverse

```swift title="Declaration"
@objc(traverse:) public static func traverse(_ object: TSWObject3D) -> [TSWObject3D]
```

### traverseVisible

```swift title="Declaration"
@objc(traverseVisible:) public static func traverseVisible(_ object: TSWObject3D) -> [TSWObject3D]
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades.swift` and module `ThreeObjC`.

