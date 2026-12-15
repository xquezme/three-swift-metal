---
title: "VolumeSlice"
sidebar_label: "VolumeSlice"
description: "Holds a slice extracted from a volume."
---

```swift title="Declaration"
public final class VolumeSlice
```

Holds a slice extracted from a volume.

```js
const slice = volume.extractSlice( 'z', 0 );
scene.add( slice.mesh );
```

```swift
let slice = volume.extractSlice(axis: "z", index: 0)
scene.add(slice.mesh)
```

## Initializers

### init

```swift title="Declaration"
public init(volume: Volume, index: Int = 0, axis: String = "z")
```

## Properties

### volume

```swift title="Declaration"
public let volume: Volume
```

### index

```swift title="Declaration"
public var index: Int
```

### axis

```swift title="Declaration"
public var axis: String
```

### geometryNeedsUpdate

```swift title="Declaration"
public var geometryNeedsUpdate = true
```

### mesh

```swift title="Declaration"
public var mesh: Mesh
```

### geometry

```swift title="Declaration"
public var geometry = PlaneGeometry(1, 1)
```

### material

```swift title="Declaration"
public var material = MeshBasicMaterial()
```

### texture

```swift title="Declaration"
public var texture = DataTexture()
```

### iLength

```swift title="Declaration"
public var iLength = 0
```

### jLength

```swift title="Declaration"
public var jLength = 0
```

### matrix

```swift title="Declaration"
public var matrix = Matrix4()
```

## Methods

### setIndex

```swift title="Declaration"
public func setIndex(_ value: Int) -> VolumeSlice
```

### setAxis

```swift title="Declaration"
public func setAxis(_ value: String) -> VolumeSlice
```

### repaint

```swift title="Declaration"
public func repaint()
```

### updateGeometry

```swift title="Declaration"
public func updateGeometry()
```

Defined in `Sources/ThreeHelpers/Utilities/VolumeSlice.swift` and module `ThreeHelpers`.

