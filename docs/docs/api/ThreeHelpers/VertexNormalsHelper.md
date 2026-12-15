---
title: "VertexNormalsHelper"
sidebar_label: "VertexNormalsHelper"
description: "A helper object that visualizes vertex normals of a mesh."
---

```swift title="Declaration"
open class VertexNormalsHelper: LineSegments
```

A helper object that visualizes vertex normals of a mesh.

```js
const helper = new VertexNormalsHelper( mesh, 1, 0xff0000 );
scene.add( helper );
```

```swift
let helper = VertexNormalsHelper(mesh, 1, 0xff0000)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ object: Mesh,
    _ size: CGFloat = 1,
    _ color: any MaterialColorConvertible = Color(0xff0000),
)
```

## Properties

### object

```swift title="Declaration"
public var object: Mesh
```

The mesh whose vertex normals are visualized.

### size

```swift title="Declaration"
public var size: CGFloat
```

The length of each normal line.

## Methods

### update

```swift title="Declaration"
public func update()
```

Rebuilds the normal line positions from the current mesh geometry and transform.

### dispose

```swift title="Declaration"
open override func dispose()
```

Defined in `Sources/ThreeHelpers/Helpers/VertexNormalsHelper.swift` and module `ThreeHelpers`.

