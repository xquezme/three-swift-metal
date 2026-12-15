---
title: "TSWShaderMaterial"
sidebar_label: "TSWShaderMaterial"
description: "Public class TSWShaderMaterial in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShaderMaterial: TSWMaterial
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(vertexShader: String, fragmentShader: String)
```

## Properties

### vertexShader

```swift title="Declaration"
@objc public var vertexShader: String
```

### fragmentShader

```swift title="Declaration"
@objc public var fragmentShader: String
```

### wireframe

```swift title="Declaration"
@objc public var wireframe: Bool
```

## Methods

### setFloatUniform

```swift title="Declaration"
@objc(setFloatUniform:value:) public func setFloatUniform(_ name: String, _ value: CGFloat)
```

### setTextureUniform

```swift title="Declaration"
@objc(setTextureUniform:value:) public func setTextureUniform(_ name: String, _ texture: TSWTexture)
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterial.swift` and module `ThreeObjC`.

