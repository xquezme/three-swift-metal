---
title: "TeapotGeometry"
sidebar_label: "TeapotGeometry"
description: "Tessellates the Utah teapot Bezier patches into an indexed triangle mesh."
---

```swift title="Declaration"
public final class TeapotGeometry: BufferGeometry
```

Tessellates the Utah teapot Bezier patches into an indexed triangle mesh.

```js
const geometry = new TeapotGeometry( 50, 18 );
```

```swift
let geometry = TeapotGeometry(size: 50, segments: 18)
```

## Initializers

### init

```swift title="Declaration"
public init(
    size: CGFloat = 50,
    segments: Int = 10,
    bottom: Bool = true,
    lid: Bool = true,
    body: Bool = true,
    fitLid: Bool = true,
    blinn: Bool = true,
)
```

Creates a teapot geometry.

- Parameters:
  - size: Relative scale of the teapot. Defaults to `50`.
  - segments: Subdivision count per patch edge. Minimum value is `2`. Defaults to `10`.
  - bottom: Whether to generate the bottom surface. Defaults to `true`.
  - lid: Whether to generate the lid. Defaults to `true`.
  - body: Whether to generate the body. Defaults to `true`.
  - fitLid: Whether to expand the lid horizontally. Defaults to `true`.
  - blinn: Whether to use the Blinn vertical scale. Defaults to `true`.

Defined in `Sources/ThreeGeometries/Polyhedra/TeapotGeometry.swift` and module `ThreeGeometries`.

