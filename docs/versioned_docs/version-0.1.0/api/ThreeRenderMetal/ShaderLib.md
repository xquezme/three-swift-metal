---
title: "ShaderLib"
sidebar_label: "ShaderLib"
description: "Built-in shader definitions matching the Three.js ShaderLib namespace."
---

```swift title="Declaration"
public enum ShaderLib
```

Built-in shader definitions matching the Three.js `ShaderLib` namespace.

Each entry stores Metal Shading Language vertex and fragment templates instead of GLSL.

```js
const shader = THREE.ShaderLib.basic;
```

```swift
let shader = ShaderLib.basic
```

## Nested Types

### Entry

```swift title="Declaration"
public struct Entry: Sendable, Equatable
```

A built-in vertex and fragment shader pair.

#### Initializers

##### init

```swift title="Declaration"
public init(
    vertexShader: String,
    fragmentShader: String,
    vertexFunction: String,
    fragmentFunction: String
)
```

#### Properties

##### vertexShader

```swift title="Declaration"
public let vertexShader: String
```

The vertex shader source template.

##### fragmentShader

```swift title="Declaration"
public let fragmentShader: String
```

The fragment shader source template.

##### vertexFunction

```swift title="Declaration"
public let vertexFunction: String
```

The vertex function name emitted by the template.

##### fragmentFunction

```swift title="Declaration"
public let fragmentFunction: String
```

The fragment function name emitted by the template.

## Properties

### basic

```swift title="Declaration"
public static let basic = entry(MeshBasicShader.shader)
```

### lambert

```swift title="Declaration"
public static let lambert = entry(MeshLambertShader.shader)
```

### phong

```swift title="Declaration"
public static let phong = entry(MeshPhongShader.shader)
```

### standard

```swift title="Declaration"
public static let standard = entry(MeshStandardShader.shader)
```

### physical

```swift title="Declaration"
public static let physical = entry(MeshStandardShader.shader)
```

### toon

```swift title="Declaration"
public static let toon = entry(MeshToonShader.shader)
```

### matcap

```swift title="Declaration"
public static let matcap = entry(MeshMatcapShader.shader)
```

### depth

```swift title="Declaration"
public static let depth = entry(MeshDepthShader.shader)
```

### distance

```swift title="Declaration"
public static let distance = entry(MeshDistanceShader.shader)
```

### normal

```swift title="Declaration"
public static let normal = entry(MeshNormalShader.shader)
```

### shadow

```swift title="Declaration"
public static let shadow = entry(ShadowShader.shader)
```

### linedashed

```swift title="Declaration"
public static let linedashed = entry(LineDashedShader.shader)
```

### points

```swift title="Declaration"
public static let points = entry(PointsShader.shader)
```

### sprite

```swift title="Declaration"
public static let sprite = entry(SpriteShader.shader)
```

### entries

```swift title="Declaration"
public static let entries: [String: Entry] = [
    "basic": basic,
    "lambert": lambert,
    "phong": phong,
    "standard": standard,
    "physical": physical,
    "toon": toon,
    "matcap": matcap,
    "depth": depth,
    "distance": distance,
    "normal": normal,
    "shadow": shadow,
    "linedashed": linedashed,
    "points": points,
    "sprite": sprite,
]
```

All built-in shader definitions keyed by Three.js name.

Defined in `Sources/ThreeRenderMetal/ShaderRegistries.swift` and module `ThreeRenderMetal`.

