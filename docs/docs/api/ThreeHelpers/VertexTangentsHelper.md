---
title: "VertexTangentsHelper"
sidebar_label: "VertexTangentsHelper"
description: "A helper object that visualizes vertex tangents of a mesh."
---

```swift title="Declaration"
open class VertexTangentsHelper: LineSegments
```

A helper object that visualizes vertex tangents of a mesh.

```js
const helper = new VertexTangentsHelper( mesh, 1, 0x00ffff );
scene.add( helper );
```

```swift
let helper = VertexTangentsHelper(mesh, 1, 0x00ffff)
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
    _ color: any MaterialColorConvertible = Color(0x00ffff),
)
```

## Properties

### object

```swift title="Declaration"
public var object: Mesh
```

The mesh whose vertex tangents are visualized.

### size

```swift title="Declaration"
public var size: CGFloat
```

The length of each tangent line.

## Methods

### update

```swift title="Declaration"
public func update()
```

Rebuilds the tangent line positions from the current mesh geometry and transform.

### dispose

```swift title="Declaration"
open override func dispose()
```

Defined in `Sources/ThreeHelpers/Helpers/VertexTangentsHelper.swift` and module `ThreeHelpers`.

