---
title: "ClippingGroup"
sidebar_label: "ClippingGroup"
description: "A group that applies clipping planes to its descendants."
---

```swift title="Declaration"
open class ClippingGroup: Group
```

A group that applies clipping planes to its descendants.

Clipping state is encoded in the scene graph, so every descendant of a
clipping group is affected by its clipping planes.

```js
const clippingGroup = new THREE.ClippingGroup();
clippingGroup.clippingPlanes = [ plane ];
scene.add( clippingGroup );
```

```swift
let clippingGroup = ClippingGroup()
clippingGroup.clippingPlanes = [plane]
scene.add(clippingGroup)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### clippingPlanes

```swift title="Declaration"
public var clippingPlanes: [Plane] = []
```

The clipping planes applied to descendants.

### enabled

```swift title="Declaration"
public var enabled: Bool = true
```

Whether clipping is enabled.

### clipIntersection

```swift title="Declaration"
public var clipIntersection: Bool = false
```

Whether to clip to the intersection rather than the union of the planes.

### clipShadows

```swift title="Declaration"
public var clipShadows: Bool = false
```

Whether shadows are clipped.

Defined in `Sources/ThreeObjects/Scene/ClippingGroup.swift` and module `ThreeObjects`.

