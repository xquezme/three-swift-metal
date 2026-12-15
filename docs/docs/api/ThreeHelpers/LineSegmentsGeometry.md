---
title: "LineSegmentsGeometry"
sidebar_label: "LineSegmentsGeometry"
description: "A series of vertex pairs forming line segments for wide-line rendering."
---

```swift title="Declaration"
open class LineSegmentsGeometry: InstancedBufferGeometry
```

A series of vertex pairs forming line segments for wide-line rendering.

```js
const geometry = new LineSegmentsGeometry();
geometry.setPositions( positions );
```

```swift
let geometry = LineSegmentsGeometry()
geometry.setPositions(positions)
```

## Initializers

### init

```swift title="Declaration"
public required override init()
```

## Methods

### applyMatrix4

```swift title="Declaration"
open override func applyMatrix4(_ matrix: Matrix4) -> Self
```

Applies a matrix to the instance start and end positions.

### setPositions

```swift title="Declaration"
open func setPositions(_ array: [CGFloat]) -> Self
```

Sets segment start and end positions from a flat array.

### setColors

```swift title="Declaration"
open func setColors(_ array: [CGFloat]) -> Self
```

Sets segment start and end colors from a flat array.

### fromWireframeGeometry

```swift title="Declaration"
public func fromWireframeGeometry(_ geometry: WireframeGeometry) -> Self
```

Configures the geometry from a wireframe geometry.

### fromEdgesGeometry

```swift title="Declaration"
public func fromEdgesGeometry(_ geometry: EdgesGeometry) -> Self
```

Configures the geometry from an edges geometry.

### fromMesh

```swift title="Declaration"
public func fromMesh(_ mesh: Mesh) -> Self
```

Configures the geometry from a mesh wireframe.

### fromLineSegments

```swift title="Declaration"
public func fromLineSegments(_ lineSegments: LineSegments) -> Self
```

Configures the geometry from non-indexed line segments.

### computeBoundingBox

```swift title="Declaration"
open override func computeBoundingBox()
```

### computeBoundingSphere

```swift title="Declaration"
open override func computeBoundingSphere()
```

Defined in `Sources/ThreeHelpers/Geometry/FatLineGeometries.swift` and module `ThreeHelpers`.

