---
title: "TSWSceneOptimizer"
sidebar_label: "TSWSceneOptimizer"
description: "Public class TSWSceneOptimizer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSceneOptimizer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(scene: TSWScene)
```

### init (2)

```swift title="Declaration"
public init(scene: TSWScene, debug: Bool)
```

## Properties

### debug

```swift title="Declaration"
@objc public var debug: Bool
```

## Methods

### toBatchedMesh

```swift title="Declaration"
public func toBatchedMesh() -> TSWScene
```

### removeEmptyNodes

```swift title="Declaration"
public func removeEmptyNodes(_ object: TSWObject3D)
```

### disposeMeshes

```swift title="Declaration"
public func disposeMeshes(_ meshes: [TSWMesh])
```

### toInstancingMesh

```swift title="Declaration"
public func toInstancingMesh() throws -> TSWScene
```

Defined in `Sources/ThreeObjC/Helpers/TSWSceneOptimizer.swift` and module `ThreeObjC`.

