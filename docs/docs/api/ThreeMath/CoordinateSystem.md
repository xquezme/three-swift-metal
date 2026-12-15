---
title: "CoordinateSystem"
sidebar_label: "CoordinateSystem"
description: "The coordinate system used by projection matrix builders."
---

```swift title="Declaration"
public enum CoordinateSystem: Int, Sendable, Hashable
```

The coordinate system used by projection matrix builders.

```js
const m = new THREE.Matrix4().makePerspective( -1, 1, 1, -1, 1, 100, THREE.WebGLCoordinateSystem );
```

```swift
let m = Matrix4().makePerspective(-1, 1, 1, -1, 1, 100, WebGLCoordinateSystem)
```

## Enumeration Cases

### webGL

```swift title="Declaration"
case webGL = 2000
```

### webGPU

```swift title="Declaration"
case webGPU = 2001
```

Defined in `Sources/ThreeMath/Math/CoordinateSystem.swift` and module `ThreeMath`.

