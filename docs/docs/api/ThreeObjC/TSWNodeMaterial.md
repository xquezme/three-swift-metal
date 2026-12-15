---
title: "TSWNodeMaterial"
sidebar_label: "TSWNodeMaterial"
description: "Public class TSWNodeMaterial in ThreeObjC."
---

```swift title="Declaration"
public class TSWNodeMaterial: TSWMaterial
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(colorNode: TSWNode?, opacityNode: TSWNode?)
```

## Properties

### isNodeMaterial

```swift title="Declaration"
@objc public var isNodeMaterial: Bool
```

### fogEnabled

```swift title="Declaration"
@objc public var fogEnabled: Bool
```

### lights

```swift title="Declaration"
@objc public var lights: Bool
```

### colorNode

```swift title="Declaration"
@objc public var colorNode: TSWNode?
```

### opacityNode

```swift title="Declaration"
@objc public var opacityNode: TSWNode?
```

### normalNode

```swift title="Declaration"
@objc public var normalNode: TSWNode?
```

### positionNode

```swift title="Declaration"
@objc public var positionNode: TSWNode?
```

### fragmentNode

```swift title="Declaration"
@objc public var fragmentNode: TSWNode?
```

### vertexNode

```swift title="Declaration"
@objc public var vertexNode: TSWNode?
```

### contextNode

```swift title="Declaration"
@objc public var contextNode: TSWContextNode?
```

### alphaTestNode

```swift title="Declaration"
@objc public var alphaTestNode: TSWNode?
```

### maskNode

```swift title="Declaration"
@objc public var maskNode: TSWNode?
```

### aoNode

```swift title="Declaration"
@objc public var aoNode: TSWNode?
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### map

```swift title="Declaration"
@objc public var map: TSWTexture?
```

### latestBuilder

```swift title="Declaration"
@objc public var latestBuilder: TSWNodeBuilder?
```

## Methods

### customProgramCacheKey

```swift title="Declaration"
@objc public func customProgramCacheKey() -> String
```

### buildShaderProgram

```swift title="Declaration"
public func buildShaderProgram() throws -> TSWNodeShaderProgram
```

### buildShaderProgram (2)

```swift title="Declaration"
public func buildShaderProgram(geometry: TSWGeometry) throws -> TSWNodeShaderProgram
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

