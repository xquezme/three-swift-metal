---
title: "TubePainter"
sidebar_label: "TubePainter"
description: "Paints tube-like meshes along a sequence of points."
---

```swift title="Declaration"
public final class TubePainter
```

Paints tube-like meshes along a sequence of points.

```js
const painter = new TubePainter();
scene.add( painter.mesh );
painter.moveTo( new THREE.Vector3() );
painter.lineTo( new THREE.Vector3( 0, 1, 0 ) );
painter.update();
```

```swift
let painter = TubePainter()
scene.add(painter.mesh)
painter.moveTo(Vector3())
painter.lineTo(Vector3(0, 1, 0))
painter.update()
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### mesh

```swift title="Declaration"
public let mesh: Mesh
```

The tube mesh to add to the scene.

## Methods

### moveTo

```swift title="Declaration"
public func moveTo(_ position: Vector3)
```

Moves the current painting position.

### lineTo

```swift title="Declaration"
public func lineTo(_ position: Vector3)
```

Draws a stroke from the current position to the given position.

### setSize

```swift title="Declaration"
public func setSize(_ value: CGFloat)
```

Sets the size of newly rendered tube segments.

### setColor

```swift title="Declaration"
public func setColor(_ color: Color)
```

Sets the color of newly rendered tube segments.

### update

```swift title="Declaration"
public func update()
```

Updates the internal geometry buffers for newly painted segments.

Defined in `Sources/ThreeHelpers/Utilities/TubePainter.swift` and module `ThreeHelpers`.

