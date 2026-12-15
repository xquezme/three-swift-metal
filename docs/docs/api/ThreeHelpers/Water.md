---
title: "Water"
sidebar_label: "Water"
description: "A reflective water surface with animated normal distortion and Fresnel mixing."
---

```swift title="Declaration"
public final class Water: Mesh
```

A reflective water surface with animated normal distortion and Fresnel mixing.

```js
const water = new Water( new THREE.PlaneGeometry( 100, 100 ), { textureWidth: 512, textureHeight: 512 } );
scene.add( water );
```

```swift
let water = Water(geometry: PlaneGeometry(100, 100), options: .init(textureWidth: 512, textureHeight: 512))
scene.add(water)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for water.

#### Properties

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

##### alpha

```swift title="Declaration"
public var alpha: CGFloat
```

##### time

```swift title="Declaration"
public var time: CGFloat
```

##### waterNormals

```swift title="Declaration"
public var waterNormals: Texture?
```

##### sunDirection

```swift title="Declaration"
public var sunDirection: Vector3
```

##### sunColor

```swift title="Declaration"
public var sunColor: Color
```

##### waterColor

```swift title="Declaration"
public var waterColor: Color
```

##### eye

```swift title="Declaration"
public var eye: Vector3
```

##### distortionScale

```swift title="Declaration"
public var distortionScale: CGFloat
```

##### side

```swift title="Declaration"
public var side: Side
```

## Initializers

### init

```swift title="Declaration"
public init(geometry: BufferGeometry, options: Options = Options())
```

Creates water for the given geometry.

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

The default water vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform sampler2D mirrorSampler;
```

The default water fragment shader source.

## Methods

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> MetalRenderTarget?
```

Returns the internal reflection render target.

### setTime

```swift title="Declaration"
public func setTime(_ time: CGFloat)
```

Advances the water time uniform.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases render target and material resources.

Defined in `Sources/ThreeHelpers/Effects/Water.swift` and module `ThreeHelpers`.

