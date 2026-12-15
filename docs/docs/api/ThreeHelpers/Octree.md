---
title: "Octree"
sidebar_label: "Octree"
description: "Spatial octree for triangle meshes."
---

```swift title="Declaration"
public final class Octree
```

Spatial octree for triangle meshes.

```js
const octree = new Octree();
octree.fromGraphNode( mesh );
```

```swift
let octree = Octree()
octree.fromGraphNode(mesh)
```

## Initializers

### init

```swift title="Declaration"
public init(box: Box3? = nil)
```

## Properties

### box

```swift title="Declaration"
public var box: Box3?
```

### bounds

```swift title="Declaration"
public var bounds = Box3()
```

### layers

```swift title="Declaration"
public let layers = Layers()
```

### trianglesPerLeaf

```swift title="Declaration"
public var trianglesPerLeaf = 8
```

### maxLevel

```swift title="Declaration"
public var maxLevel = 16
```

### subTrees

```swift title="Declaration"
public var subTrees: [Octree] = []
```

### triangles

```swift title="Declaration"
public var triangles: [Triangle] = []
```

## Methods

### addTriangle

```swift title="Declaration"
public func addTriangle(_ triangle: Triangle) -> Octree
```

### calcBox

```swift title="Declaration"
public func calcBox() -> Octree
```

### split

```swift title="Declaration"
public func split(level: Int) -> Octree
```

### build

```swift title="Declaration"
public func build() -> Octree
```

### getRayTriangles

```swift title="Declaration"
public func getRayTriangles(_ ray: Ray, _ result: inout [Triangle])
```

### rayIntersect

```swift title="Declaration"
public func rayIntersect(_ ray: Ray) -> OctreeRayResult?
```

### fromGraphNode

```swift title="Declaration"
public func fromGraphNode(_ group: Object3D) -> Octree
```

### getSphereTriangles

```swift title="Declaration"
public func getSphereTriangles(_ sphere: Sphere, _ result: inout [Triangle])
```

### getBoxTriangles

```swift title="Declaration"
public func getBoxTriangles(_ target: Box3, _ result: inout [Triangle])
```

### boxIntersect

```swift title="Declaration"
public func boxIntersect(_ target: Box3) -> OctreeCollision?
```

### sphereIntersect

```swift title="Declaration"
public func sphereIntersect(_ sphere: Sphere) -> OctreeCollision?
```

### getCapsuleTriangles

```swift title="Declaration"
public func getCapsuleTriangles(_ capsule: Capsule, _ result: inout [Triangle])
```

### capsuleIntersect

```swift title="Declaration"
public func capsuleIntersect(_ capsule: Capsule) -> OctreeCollision?
```

### clear

```swift title="Declaration"
public func clear() -> Octree
```

Defined in `Sources/ThreeHelpers/Pipeline/Octree.swift` and module `ThreeHelpers`.

