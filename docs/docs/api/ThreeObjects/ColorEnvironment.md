---
title: "ColorEnvironment"
sidebar_label: "ColorEnvironment"
description: "A scene with a uniform color for PMREM environment generation."
---

```swift title="Declaration"
public final class ColorEnvironment: Scene
```

A scene with a uniform color for PMREM environment generation.

```js
const environment = new ColorEnvironment( 0x00ff00 );
const envMap = pmremGenerator.fromScene( environment ).texture;
scene.environment = envMap;
```

```swift
let environment = ColorEnvironment(0x00ff00)
let envMap = generator.fromScene(environment).texture
scene.environment = envMap
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(color: Color)
```

Creates a color environment scene.

### init (3)

```swift title="Declaration"
public convenience init(_ hex: Int)
```

Creates a color environment scene from a hex color.

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases the sphere geometry and material.

Defined in `Sources/ThreeObjects/Core/ColorEnvironment.swift` and module `ThreeObjects`.

