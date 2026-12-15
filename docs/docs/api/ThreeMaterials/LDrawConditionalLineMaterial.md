---
title: "LDrawConditionalLineMaterial"
sidebar_label: "LDrawConditionalLineMaterial"
description: "Shader material that discards LDraw conditional line segments whose"
---

```swift title="Declaration"
open class LDrawConditionalLineMaterial: ShaderMaterial
```

Shader material that discards LDraw conditional line segments whose
control points lie on opposite sides of the segment.

```js
const material = new LDrawConditionalLineMaterial();
```

```swift
let material = LDrawConditionalLineMaterial()
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(color: Color, opacity: CGFloat = 1)
```

Creates a material with optional color and opacity values.

## Properties

### isLDrawConditionalLineMaterial

```swift title="Declaration"
public let isLDrawConditionalLineMaterial: Bool = true
```

Whether this object is an LDraw conditional line material.

### color

```swift title="Declaration"
public var color: Color
```

The line color.

### opacity

```swift title="Declaration"
public override var opacity: CGFloat
```

Defined in `Sources/ThreeMaterials/Basic/LDrawConditionalLineMaterial.swift` and module `ThreeMaterials`.

