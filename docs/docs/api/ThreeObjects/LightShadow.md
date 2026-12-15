---
title: "LightShadow"
sidebar_label: "LightShadow"
description: "Abstract base class for light shadow configuration."
---

```swift title="Declaration"
open class LightShadow
```

Abstract base class for light shadow configuration.

```js
const shadow = new THREE.LightShadow( new THREE.OrthographicCamera( -5, 5, 5, -5, 0.5, 500 ) );
shadow.mapSize.set( 1024, 1024 );
```

```swift
let shadow = LightShadow(OrthographicCamera(-5, 5, 5, -5, 0.5, 500))
shadow.mapSize.set(1024, 1024)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(_ camera: Camera)
```

Creates a light shadow using the given shadow camera.

## Properties

### camera

```swift title="Declaration"
public var camera: Camera
```

The light's view of the world.

### intensity

```swift title="Declaration"
public var intensity: CGFloat = 1
```

The intensity of the shadow.

### bias

```swift title="Declaration"
public var bias: CGFloat = 0
```

The shadow map bias.

### biasNode

```swift title="Declaration"
public var biasNode: AnyObject?
```

An optional node-based bias override.

### normalBias

```swift title="Declaration"
public var normalBias: CGFloat = 0
```

The offset applied along the surface normal when reading the shadow map.

### radius

```swift title="Declaration"
public var radius: CGFloat = 1
```

The blur radius of the shadow edges.

### blurSamples

```swift title="Declaration"
public var blurSamples: Int = 8
```

The number of samples used when blurring a VSM shadow map.

### mapSize

```swift title="Declaration"
public var mapSize: Vector2 = Vector2(512, 512)
```

The width and height of the shadow map.

### mapType

```swift title="Declaration"
public var mapType: TextureDataType = UnsignedByteType
```

The data type of the shadow map texture.

### map

```swift title="Declaration"
public var map: RenderTarget?
```

The shadow map render target, computed during rendering.

### mapPass

```swift title="Declaration"
public var mapPass: RenderTarget?
```

The distribution map render target, computed during rendering.

### matrix

```swift title="Declaration"
public var matrix: Matrix4 = Matrix4()
```

The matrix mapping world space to shadow map space.

### autoUpdate

```swift title="Declaration"
public var autoUpdate: Bool = true
```

Whether the shadow map is updated automatically each frame.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool = false
```

Whether the shadow map needs an update in the next render call.

## Methods

### getViewportCount

```swift title="Declaration"
open func getViewportCount() -> Int
```

Returns the number of viewports that need to be rendered for this shadow.

### getCamera

```swift title="Declaration"
open func getCamera(_ viewportIndex: Int = 0) -> Camera
```

Returns the camera that renders the shadow for the given viewport.

### getFrustum

```swift title="Declaration"
public func getFrustum() -> Frustum
```

Returns the shadow camera frustum used for culling.

### updateMatrices

```swift title="Declaration"
open func updateMatrices(_ light: Light)
```

Updates the shadow matrices and frustum for the given light.

### getViewport

```swift title="Declaration"
open func getViewport(_ viewportIndex: Int) -> Vector4?
```

Returns the viewport definition for the given viewport index.

### getFrameExtents

```swift title="Declaration"
open func getFrameExtents() -> Vector2
```

Returns the frame extents of the shadow atlas.

### dispose

```swift title="Declaration"
open func dispose()
```

Releases the shadow map resources.

### copy

```swift title="Declaration"
open func copy(_ source: LightShadow) -> Self
```

Copies values from the given light shadow.

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new light shadow with copied values.

### toJSON

```swift title="Declaration"
open func toJSON() -> [String: Any]
```

Serializes the light shadow into a JSON-compatible dictionary.

Defined in `Sources/ThreeObjects/Lights/LightShadow.swift` and module `ThreeObjects`.

