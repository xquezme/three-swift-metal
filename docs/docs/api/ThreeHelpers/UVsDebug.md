---
title: "UVsDebug"
sidebar_label: "UVsDebug"
description: "Renders a geometry UV layout into a debug image."
---

```swift title="Declaration"
public enum UVsDebug
```

Renders a geometry UV layout into a debug image.

```js
const canvas = UVsDebug( new THREE.SphereGeometry(), 512 );
```

```swift
let image = UVsDebug.createImage(for: SphereGeometry(), size: 512)
```

## Methods

### createImage

```swift title="Declaration"
public static func createImage(for geometry: BufferGeometry, size: Int = 1024) -> CGImage?
```

Draws UV triangles and returns a white-background debug image.

Defined in `Sources/ThreeHelpers/Pipeline/UVsDebug.swift` and module `ThreeHelpers`.

