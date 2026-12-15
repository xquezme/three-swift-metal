---
title: "LightMapper"
sidebar_label: "LightMapper"
description: "Accumulates irradiance samples into an offscreen lightmap texture."
---

```swift title="Declaration"
public final class LightMapper
```

Accumulates irradiance samples into an offscreen lightmap texture.

```js
const mapper = new LightMapper( renderer, 256, irradianceNode );
mapper.addObjects( meshes );
mapper.update( 1 );
```

```swift
let mapper = LightMapper(renderer: renderer, size: 256)
mapper.addObjects(meshes)
mapper.update()
```

## Initializers

### init

```swift title="Declaration"
public init(
    renderer: MetalRenderer,
    size: Int,
    irradianceNode: IrradianceNode? = nil,
    lights: [Light] = [],
)
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### size

```swift title="Declaration"
public let size: Int
```

### irradianceNode

```swift title="Declaration"
public var irradianceNode: IrradianceNode?
```

### samples

```swift title="Declaration"
public var samples = 0
```

### texture

```swift title="Declaration"
public var texture: Texture
```

### accumulation

```swift title="Declaration"
public var accumulation: MetalRenderTarget?
```

### renderTarget

```swift title="Declaration"
public var renderTarget: MetalRenderTarget?
```

### scene

```swift title="Declaration"
public var scene = Scene()
```

### camera

```swift title="Declaration"
public var camera = OrthographicCamera(-1, 1, 1, -1, 0, 1)
```

### objects

```swift title="Declaration"
public var objects: [Mesh] = []
```

### proxies

```swift title="Declaration"
public var proxies: [Mesh] = []
```

### frontMaterial

```swift title="Declaration"
public var frontMaterial: ShaderMaterial
```

### backMaterial

```swift title="Declaration"
public var backMaterial: ShaderMaterial
```

### jitter

```swift title="Declaration"
public var jitter = Vector2()
```

### sample

```swift title="Declaration"
public var sample: CGFloat = 0
```

### lights

```swift title="Declaration"
public var lights: [Light]
```

## Methods

### addObjects

```swift title="Declaration"
public func addObjects(_ objects: [Mesh])
```

Registers meshes to bake by adding proxy meshes to the bake scene.

### update

```swift title="Declaration"
public func update(samples: Int = 1)
```

Renders one or more accumulation samples and resolves the lightmap target.

### reset

```swift title="Declaration"
public func reset()
```

Resets accumulated samples.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases targets and bake materials.

## Type Aliases

### IrradianceNode

```swift title="Declaration"
public typealias IrradianceNode = @MainActor (Vector3, Vector3, CGFloat) -> Vector4
```

Defined in `Sources/ThreeHelpers/Pipeline/LightMapper.swift` and module `ThreeHelpers`.

