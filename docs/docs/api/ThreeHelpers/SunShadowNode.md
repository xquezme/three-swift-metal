---
title: "SunShadowNode"
sidebar_label: "SunShadowNode"
description: "Cascaded sun shadow node with TSL cascade-blend shader emission."
---

```swift title="Declaration"
public final class SunShadowNode: Node
```

Cascaded sun shadow node with TSL cascade-blend shader emission.

```js
const shadow = sunShadow( sunLight );
```

```swift
let shadow = sunShadow(light: sunLight)
let node = shadow.setupShadow(builder: builder)
```

## Initializers

### init

```swift title="Declaration"
public init(light: SunLight, shadow: SunLightShadow? = nil)
```

## Properties

### type

```swift title="Declaration"
public static let type = "SunShadowNode"
public let light: SunLight
```

### shadow

```swift title="Declaration"
public var shadow: SunLightShadow?
```

### cascadeCount

```swift title="Declaration"
public var cascadeCount: Int = SunLightShadow.cascadeCount
```

### maxFar

```swift title="Declaration"
public var maxFar: CGFloat = 100
```

### scene

```swift title="Declaration"
public var scene: Scene?
```

### atlasSize

```swift title="Declaration"
public var atlasSize: Vector2
```

### shadowTexture

```swift title="Declaration"
public var shadowTexture: Texture?
```

### shadowMapNode

```swift title="Declaration"
public var shadowMapNode: Node?
```

## Methods

### getNodeType

```swift title="Declaration"
public override func getNodeType(_ builder: NodeBuilder) -> String
```

### setup

```swift title="Declaration"
public func setup(_ scene: Scene)
```

### vsmPass

```swift title="Declaration"
public func vsmPass()
```

### updateMatrices

```swift title="Declaration"
public func updateMatrices(viewCamera: Camera)
```

### setupRenderTarget

```swift title="Declaration"
public func setupRenderTarget(
    shadow: SunLightShadow? = nil,
    texture: Texture? = nil,
) -> Texture
```

Configures the shadow atlas texture used by the cascade shader.

### setupShadow

```swift title="Declaration"
public func setupShadow(builder: NodeBuilder? = nil, viewCamera: Camera? = nil) -> Node
```

Builds the cascade blending node graph used by node materials.

Defined in `Sources/ThreeHelpers/Lights/SunLightNode.swift` and module `ThreeHelpers`.

