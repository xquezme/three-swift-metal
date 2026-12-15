---
title: "LineMaterial"
sidebar_label: "LineMaterial"
description: "Material parameters for fat lines."
---

```swift title="Declaration"
open class LineMaterial: LineBasicMaterial
```

Material parameters for fat lines.

```js
const material = new LineMaterial( { color: 0xff0000, linewidth: 5 } );
```

```swift
let material = LineMaterial()
material.color = Color(0xff0000)
material.linewidth = 5
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### worldUnits

```swift title="Declaration"
public var worldUnits: Bool = false
```

Line width in pixels or world units.

### dashed

```swift title="Declaration"
public var dashed: Bool = false
```

Whether dashed line spacing is enabled.

### dashScale

```swift title="Declaration"
public var dashScale: CGFloat = 1
```

Scale for dash distances.

### dashSize

```swift title="Declaration"
public var dashSize: CGFloat = 1
```

Length of dashes in pixels.

### gapSize

```swift title="Declaration"
public var gapSize: CGFloat = 1
```

Length of gaps in pixels.

### dashOffset

```swift title="Declaration"
public var dashOffset: CGFloat = 0
```

Offset into the dash pattern.

### resolution

```swift title="Declaration"
public var resolution = Vector2(1, 1)
```

Viewport resolution for screen-space line width.

Defined in `Sources/ThreeHelpers/Geometry/FatLineObjects.swift` and module `ThreeHelpers`.

