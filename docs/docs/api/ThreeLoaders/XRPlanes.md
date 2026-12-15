---
title: "XRPlanes"
sidebar_label: "XRPlanes"
description: "A container that turns detected XR planes into thin box meshes."
---

```swift title="Declaration"
public final class XRPlanes: Object3D
```

A container that turns detected XR planes into thin box meshes.

```js
const planes = new XRPlanes( renderer );
scene.add( planes );
```

```swift
let planes = XRPlanes()
scene.add(planes)
```

## Nested Types

### Plane

```swift title="Declaration"
public struct Plane
```

A detected plane polygon and pose.

#### Properties

##### id

```swift title="Declaration"
public var id: String
```

The stable plane identifier used for change tracking.

##### polygon

```swift title="Declaration"
public var polygon: [Vector3]
```

The polygon points in plane space.

##### matrix

```swift title="Declaration"
public var matrix: Matrix4
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer? = nil)
```

Creates a plane container.

- Parameter renderer: An optional renderer for API compatibility.

### init (2)

```swift title="Declaration"
public required init()
```

Creates an empty plane container.

## Properties

### currentPlanes

```swift title="Declaration"
public private(set) var currentPlanes: [String: Mesh] = [:]
```

The tracked planes and their meshes.

## Methods

### updatePlanes

```swift title="Declaration"
public func updatePlanes(_ planes: [Plane])
```

Updates the plane meshes from the currently detected planes.

Dispatches `planeschanged` when any mesh is added or removed.

Defined in `Sources/ThreeLoaders/XR/XRPlanes.swift` and module `ThreeLoaders`.

