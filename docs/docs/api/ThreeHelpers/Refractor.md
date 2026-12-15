---
title: "Refractor"
sidebar_label: "Refractor"
description: "A flat refractive surface that renders the scene through a clipped virtual camera."
---

```swift title="Declaration"
public final class Refractor: Mesh
```

A flat refractive surface that renders the scene through a clipped virtual camera.

```js
const refractor = new Refractor( new THREE.PlaneGeometry( 100, 100 ), { color: 0xcbcbcb } );
scene.add( refractor );
```

```swift
let refractor = Refractor(geometry: PlaneGeometry(100, 100), options: .init(color: Color(0xcbcbcb)))
scene.add(refractor)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for a refractor.

#### Properties

##### color

```swift title="Declaration"
public var color: Color
```

##### textureWidth

```swift title="Declaration"
public var textureWidth: Int
```

The refraction texture width. Defaults to `512`.

##### textureHeight

```swift title="Declaration"
public var textureHeight: Int
```

The refraction texture height. Defaults to `512`.

##### clipBias

```swift title="Declaration"
public var clipBias: CGFloat
```

The clip-plane bias. Defaults to `0`.

##### shader

```swift title="Declaration"
public var shader: RefractorShader?
```

The shader used to project the refraction. Defaults to `RefractorShader()`.

##### multisample

```swift title="Declaration"
public var multisample: Int
```

The requested MSAA sample count. Defaults to `4`.

## Initializers

### init

```swift title="Declaration"
public init(geometry: BufferGeometry, options: Options = Options())
```

Creates a refractor for the given geometry.

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### isRefractor

```swift title="Declaration"
public let isRefractor: Bool = true
```

Whether this object is a refractor.

### camera

```swift title="Declaration"
public let camera = PerspectiveCamera()
```

The virtual camera used to render the refracted scene.

## Methods

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> MetalRenderTarget?
```

Returns the internal refraction render target.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases render target and material resources.

Defined in `Sources/ThreeHelpers/Effects/Refractor.swift` and module `ThreeHelpers`.

