---
title: "Water2"
sidebar_label: "Water2"
description: "A dual reflection and refraction water surface with flowing normal maps."
---

```swift title="Declaration"
public final class Water2: Mesh
```

A dual reflection and refraction water surface with flowing normal maps.

```js
const water = new Water2( geometry, { color: 0xffffff, textureWidth: 512, textureHeight: 512 } );
scene.add( water );
```

```swift
let water = Water2(geometry: PlaneGeometry(10, 10), options: .init(textureWidth: 512, textureHeight: 512))
scene.add(water)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for dual-pass water.

#### Properties

##### color

```swift title="Declaration"
public var color: Color
```

##### textureWidth

```swift title="Declaration"
public var textureWidth: Int
```

##### textureHeight

```swift title="Declaration"
public var textureHeight: Int
```

##### clipBias

```swift title="Declaration"
public var clipBias: CGFloat
```

##### flowDirection

```swift title="Declaration"
public var flowDirection: Vector2
```

##### flowSpeed

```swift title="Declaration"
public var flowSpeed: CGFloat
```

##### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat
```

##### scale

```swift title="Declaration"
public var scale: CGFloat
```

##### normalMap0

```swift title="Declaration"
public var normalMap0: Texture?
```

##### normalMap1

```swift title="Declaration"
public var normalMap1: Texture?
```

## Initializers

### init

```swift title="Declaration"
public init(geometry: BufferGeometry, options: Options = Options())
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### isWater

```swift title="Declaration"
public let isWater: Bool = true
```

Whether this object is water.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    uniform mat4 textureMatrix;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

The default fragment shader source.

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases reflection and refraction resources.

Defined in `Sources/ThreeHelpers/Effects/Water2.swift` and module `ThreeHelpers`.

