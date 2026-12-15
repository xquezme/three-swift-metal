---
title: "OctreeHelper"
sidebar_label: "OctreeHelper"
description: "Visualizes an Octree as yellow wireframe boxes."
---

```swift title="Declaration"
public final class OctreeHelper: LineSegments
```

Visualizes an `Octree` as yellow wireframe boxes.

```js
const helper = new OctreeHelper( octree );
scene.add( helper );
```

```swift
let helper = OctreeHelper(octree: octree)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public init(octree: Octree, color: Color = Color(0xffff00))
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### octree

```swift title="Declaration"
public let octree: Octree
```

### color

```swift title="Declaration"
public let color: Color
```

## Methods

### update

```swift title="Declaration"
public func update()
```

### dispose

```swift title="Declaration"
public override func dispose()
```

Defined in `Sources/ThreeHelpers/Pipeline/OctreeHelper.swift` and module `ThreeHelpers`.

