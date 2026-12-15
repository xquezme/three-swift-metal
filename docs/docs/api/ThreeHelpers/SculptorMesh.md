---
title: "SculptorMesh"
sidebar_label: "SculptorMesh"
description: "A mutable sculpting mesh storing vertex, normal, triangle, and face arrays."
---

```swift title="Declaration"
public final class SculptorMesh
```

A mutable sculpting mesh storing vertex, normal, triangle, and face arrays.

```js
const mesh = new SculptorMesh();
mesh.initFromGeometry( geometry );
```

```swift
let mesh = SculptorMesh()
mesh.initFromGeometry(geometry)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### vertices

```swift title="Declaration"
public var vertices: [CGFloat] = []
```

### normals

```swift title="Declaration"
public var normals: [CGFloat] = []
```

### renderNormals

```swift title="Declaration"
public var renderNormals: [CGFloat] = []
```

### faces

```swift title="Declaration"
public var faces: [Int] = []
```

### triangles

```swift title="Declaration"
public var triangles: [Int] = []
```

### verticesRingVert

```swift title="Declaration"
public var verticesRingVert: [Int] = []
```

### verticesRingFace

```swift title="Declaration"
public var verticesRingFace: [Int] = []
```

### verticesOnEdge

```swift title="Declaration"
public var verticesOnEdge: [Int] = []
```

### verticesTagFlags

```swift title="Declaration"
public var verticesTagFlags: [Int] = []
```

### verticesSculptFlags

```swift title="Declaration"
public var verticesSculptFlags: [Int] = []
```

### faceNormals

```swift title="Declaration"
public var faceNormals: [CGFloat] = []
```

### faceBoxes

```swift title="Declaration"
public var faceBoxes: [CGFloat] = []
```

### faceCenters

```swift title="Declaration"
public var faceCenters: [CGFloat] = []
```

### facePosInLeaf

```swift title="Declaration"
public var facePosInLeaf: [Int] = []
```

### faceLeaf

```swift title="Declaration"
public var faceLeaf: [Int] = []
```

### facesTagFlags

```swift title="Declaration"
public var facesTagFlags: [Int] = []
```

### topologyVersion

```swift title="Declaration"
public var topologyVersion = 0
```

### sculptFlag

```swift title="Declaration"
public var sculptFlag = 0
```

### tagFlag

```swift title="Declaration"
public var tagFlag = 0
```

## Methods

### getNbVertices

```swift title="Declaration"
public func getNbVertices() -> Int
```

### getNbFaces

```swift title="Declaration"
public func getNbFaces() -> Int
```

### getNbTriangles

```swift title="Declaration"
public func getNbTriangles() -> Int
```

### getVertices

```swift title="Declaration"
public func getVertices() -> [CGFloat]
```

### getNormals

```swift title="Declaration"
public func getNormals() -> [CGFloat]
```

### getRenderNormals

```swift title="Declaration"
public func getRenderNormals() -> [CGFloat]
```

### getFaces

```swift title="Declaration"
public func getFaces() -> [Int]
```

### getTriangles

```swift title="Declaration"
public func getTriangles() -> [Int]
```

### getVerticesRingVert

```swift title="Declaration"
public func getVerticesRingVert() -> [Int]
```

### getVerticesRingFace

```swift title="Declaration"
public func getVerticesRingFace() -> [Int]
```

### getVerticesOnEdge

```swift title="Declaration"
public func getVerticesOnEdge() -> [Int]
```

### getVerticesTagFlags

```swift title="Declaration"
public func getVerticesTagFlags() -> [Int]
```

### getVerticesSculptFlags

```swift title="Declaration"
public func getVerticesSculptFlags() -> [Int]
```

### getFaceNormals

```swift title="Declaration"
public func getFaceNormals() -> [CGFloat]
```

### getFaceBoxes

```swift title="Declaration"
public func getFaceBoxes() -> [CGFloat]
```

### getFaceCenters

```swift title="Declaration"
public func getFaceCenters() -> [CGFloat]
```

### getFacePosInLeaf

```swift title="Declaration"
public func getFacePosInLeaf() -> [Int]
```

### getFaceLeaf

```swift title="Declaration"
public func getFaceLeaf() -> [Int]
```

### getFacesTagFlags

```swift title="Declaration"
public func getFacesTagFlags() -> [Int]
```

### getTopologyVersion

```swift title="Declaration"
public func getTopologyVersion() -> Int
```

### getSculptFlag

```swift title="Declaration"
public func getSculptFlag() -> Int
```

### nextTagFlag

```swift title="Declaration"
public func nextTagFlag() -> Int
```

### nextSculptFlag

```swift title="Declaration"
public func nextSculptFlag() -> Int
```

### addNbVertice

```swift title="Declaration"
public func addNbVertice(_ nb: Int)
```

### addNbFace

```swift title="Declaration"
public func addNbFace(_ nb: Int)
```

### markTopologyChanged

```swift title="Declaration"
public func markTopologyChanged()
```

### initFromGeometry

```swift title="Declaration"
public func initFromGeometry(_ geometry: BufferGeometry)
```

Initializes mesh arrays from a BufferGeometry.

### getVerticesFromFaces

```swift title="Declaration"
public func getVerticesFromFaces(_ iFaces: [Int]) -> [Int]
```

Returns unique vertices referenced by the given faces.

### getFacesFromVertices

```swift title="Declaration"
public func getFacesFromVertices(_ iVerts: [Int]) -> [Int]
```

Returns faces that reference any vertex in `iVerts`.

### expandsFaces

```swift title="Declaration"
public func expandsFaces(_ iFaces: [Int], _ nRing: Int) -> [Int]
```

Expands a face selection by a number of vertex/face rings.

### expandsVertices

```swift title="Declaration"
public func expandsVertices(_ iVerts: [Int], _ nRing: Int) -> [Int]
```

Expands a vertex selection by a number of face rings.

### updateRenderTriangles

```swift title="Declaration"
public func updateRenderTriangles(_ iFaces: [Int])
```

### updateVerticesOnEdge

```swift title="Declaration"
public func updateVerticesOnEdge(_ iVerts: [Int])
```

### updateTopology

```swift title="Declaration"
public func updateTopology(_ iFaces: [Int], _ iVerts: [Int])
```

### reAllocateArrays

```swift title="Declaration"
public func reAllocateArrays(_ nbAddElements: Int)
```

### balanceOctree

```swift title="Declaration"
public func balanceOctree()
```

### intersectRay

```swift title="Declaration"
public func intersectRay(_ vNear: Vector3, _ eyeDir: Vector3) -> [Int]
```

Returns candidate faces intersecting a local-space ray.

### intersectSphere

```swift title="Declaration"
public func intersectSphere(_ center: Vector3, _ radiusSq: CGFloat, collectLeaves: Bool = false) -> [Int]
```

Returns candidate faces intersecting a local-space sphere.

Defined in `Sources/ThreeHelpers/Generators/SculptorMesh.swift` and module `ThreeHelpers`.

