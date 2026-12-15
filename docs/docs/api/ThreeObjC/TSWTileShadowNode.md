---
title: "TSWTileShadowNode"
sidebar_label: "TSWTileShadowNode"
description: "Public class TSWTileShadowNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWTileShadowNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithLight:options:) public init(light: TSWLight, options: TSWTileShadowNodeOptions)
```

## Properties

### type

```swift title="Declaration"
@objc public static var type: String
```

### originalLight

```swift title="Declaration"
@objc public var originalLight: TSWLight
```

### config

```swift title="Declaration"
@objc public var config: TSWTileShadowNodeConfig
```

### debug

```swift title="Declaration"
@objc public var debug: Bool
```

### shadowSize

```swift title="Declaration"
@objc public var shadowSize: TSWTileShadowBounds
```

### initialLightDirection

```swift title="Declaration"
@objc public var initialLightDirection: TSWVector3
```

### tiles

```swift title="Declaration"
@objc public var tiles: [TSWTileShadowTile]
```

### lights

```swift title="Declaration"
@objc public var lights: [TSWDirectionalLight]
```

### shadowNodes

```swift title="Declaration"
@objc public var shadowNodes: [TSWTileShadowEntry]
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWTexture?
```

### shadowTexture

```swift title="Declaration"
@objc public var shadowTexture: TSWTexture?
```

### isInitialized

```swift title="Declaration"
@objc public var isInitialized: Bool
```

## Methods

### generateTiles

```swift title="Declaration"
@objc(generateTiles:tilesY:) public func generateTiles(_ tilesX: Int, _ tilesY: Int) -> [TSWTileShadowTile]
```

### updateLightDirection

```swift title="Declaration"
@objc(updateLightDirection) public func updateLightDirection()
```

### initialize

```swift title="Declaration"
@objc(initializeParent:) public func initialize(parent: TSWObject3D?)
```

### update

```swift title="Declaration"
@objc(update) public func update()
```

### makeRenderPlan

```swift title="Declaration"
@objc(makeRenderPlanScene:camera:) public func makeRenderPlan(
    scene: TSWScene,
    camera: TSWCamera,
) -> [TSWTileShadowRenderItem]
```

### disposeLightsAndNodes

```swift title="Declaration"
@objc(disposeLightsAndNodes) public func disposeLightsAndNodes()
```

### disposeResources

```swift title="Declaration"
@objc(disposeResources) public func disposeResources()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

