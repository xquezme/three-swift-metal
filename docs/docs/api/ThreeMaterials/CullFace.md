---
title: "CullFace"
sidebar_label: "CullFace"
description: "Which faces are culled during rasterization."
---

```swift title="Declaration"
public enum CullFace: Int, Sendable, Hashable
```

Which faces are culled during rasterization.

```js
material.side = THREE.FrontSide;
renderer.setFaceCulling( THREE.CullFaceBack );
```

```swift
let face = CullFace.back
```

## Enumeration Cases

### none

```swift title="Declaration"
case none = 0
```

Disables face culling.

### back

```swift title="Declaration"
case back = 1
```

Culls back faces.

### front

```swift title="Declaration"
case front = 2
```

Culls front faces.

### frontBack

```swift title="Declaration"
case frontBack = 3
```

Culls front and back faces.

Defined in `Sources/ThreeMaterials/Core/CullFace.swift` and module `ThreeMaterials`.

