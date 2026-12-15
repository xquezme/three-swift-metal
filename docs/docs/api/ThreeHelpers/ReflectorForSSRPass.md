---
title: "ReflectorForSSRPass"
sidebar_label: "ReflectorForSSRPass"
description: "A reflector variant that exposes its reflection pass for screen-space reflection chains."
---

```swift title="Declaration"
public final class ReflectorForSSRPass: Mesh
```

A reflector variant that exposes its reflection pass for screen-space reflection chains.

```js
const reflector = new ReflectorForSSRPass( geometry, { maxDistance: 120 } );
reflector.doRender( renderer, scene, camera );
```

```swift
let reflector = ReflectorForSSRPass(geometry: PlaneGeometry(10, 10), options: .init(maxDistance: 120))
reflector.doRender(renderer: renderer, scene: scene, camera: camera)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for the SSR reflector.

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

##### resolution

```swift title="Declaration"
public var resolution: Vector2
```

##### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat
```

##### opacity

```swift title="Declaration"
public var opacity: CGFloat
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

### isReflectorForSSRPass

```swift title="Declaration"
public let isReflectorForSSRPass: Bool = true
```

Whether this object is an SSR reflector.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool = false
```

Whether the reflector needs an update.

### maxDistance

```swift title="Declaration"
public var maxDistance: CGFloat
```

The maximum reflection distance used by the shader.

### opacity

```swift title="Declaration"
public var opacity: CGFloat
```

The reflection opacity used by the shader.

### color

```swift title="Declaration"
public var color: Color
```

The reflection tint color.

### resolution

```swift title="Declaration"
public var resolution: Vector2
```

The screen resolution used by the shader.

### distanceAttenuation

```swift title="Declaration"
public var distanceAttenuation: Bool = true
```

Whether distance attenuation is enabled.

### fresnel

```swift title="Declaration"
public var fresnel: Bool = true
```

Whether the Fresnel term is enabled.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    uniform mat4 textureMatrix;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

## Methods

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> MetalRenderTarget?
```

Returns the internal reflection render target.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases render target and material resources.

### doRender

```swift title="Declaration"
public func doRender(renderer: MetalRenderer, scene: Scene, camera: Camera)
```

Renders the reflected scene into the internal render target.

Defined in `Sources/ThreeHelpers/Effects/ReflectorForSSRPass.swift` and module `ThreeHelpers`.

