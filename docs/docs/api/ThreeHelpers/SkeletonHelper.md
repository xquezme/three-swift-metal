---
title: "SkeletonHelper"
sidebar_label: "SkeletonHelper"
description: "A helper object to assist with visualizing a Skeleton."
---

```swift title="Declaration"
open class SkeletonHelper: LineSegments
```

A helper object to assist with visualizing a `Skeleton`.

```js
const helper = new THREE.SkeletonHelper( skinnedMesh );
scene.add( helper );
```

```swift
let helper = SkeletonHelper(skinnedMesh)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ object: Object3D)
```

Creates a skeleton helper for the given object.

## Properties

### root

```swift title="Declaration"
public var root: Object3D
```

The object being visualized.

### bones

```swift title="Declaration"
public var bones: [Bone]
```

The list of bones that the helper visualizes.

## Methods

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

### setColors

```swift title="Declaration"
public func setColors(_ color1: Color, _ color2: Color) -> Self
```

Defines the two alternating bone line colors.

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/SkeletonHelper.swift` and module `ThreeHelpers`.

