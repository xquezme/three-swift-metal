---
title: "Reflector"
sidebar_label: "Reflector"
description: "A flat reflective surface that renders a mirrored view of the scene."
---

```swift title="Declaration"
public final class Reflector: Mesh
```

A flat reflective surface that renders a mirrored view of the scene.

```js
const reflector = new Reflector( new THREE.PlaneGeometry( 100, 100 ), { clipBias: 0.003 } );
scene.add( reflector );
```

```swift
let reflector = Reflector(geometry: PlaneGeometry(100, 100), options: .init(clipBias: 0.003))
scene.add(reflector)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for a reflector.

#### Properties

##### color

```swift title="Declaration"
public var color: Color
```

##### textureWidth

```swift title="Declaration"
public var textureWidth: Int
```

The reflection texture width. Defaults to `512`.

##### textureHeight

```swift title="Declaration"
public var textureHeight: Int
```

The reflection texture height. Defaults to `512`.

##### clipBias

```swift title="Declaration"
public var clipBias: CGFloat
```

The clip-plane bias. Defaults to `0`.

##### shader

```swift title="Declaration"
public var shader: ReflectorShader?
```

The shader used to project the reflection. Defaults to `ReflectorShader()`.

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

Creates a reflector for the given geometry.

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### forceUpdate

```swift title="Declaration"
public var forceUpdate: Bool = false
```

Whether to update the reflection even when the reflector faces away.

### isReflector

```swift title="Declaration"
public let isReflector: Bool = true
```

Whether this object is a reflector.

## Methods

### getRenderTarget

```swift title="Declaration"
public func getRenderTarget() -> MetalRenderTarget?
```

Returns the internal reflection render target.

### getReflectionCamera

```swift title="Declaration"
public func getReflectionCamera(_ camera: Camera) -> Camera
```

Returns the reflection camera associated with the given scene camera.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases render target and material resources.

Defined in `Sources/ThreeHelpers/Effects/Reflector.swift` and module `ThreeHelpers`.

