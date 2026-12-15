---
title: "TSWWebGLNodeEnvironmentNode"
sidebar_label: "TSWWebGLNodeEnvironmentNode"
description: "Public class TSWWebGLNodeEnvironmentNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeEnvironmentNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(texture: TSWTexture, intensity: CGFloat)
```

### init (2)

```swift title="Declaration"
public convenience init(texture: TSWTexture)
```

## Properties

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### textureNode

```swift title="Declaration"
@objc public var textureNode: TSWTextureNode
```

### isCube

```swift title="Declaration"
@objc public var isCube: Bool
```

### intensityUniform

```swift title="Declaration"
@objc public var intensityUniform: TSWUniformNode
```

### intensity

```swift title="Declaration"
@objc public var intensity: CGFloat
```

## Methods

### setIntensity

```swift title="Declaration"
@objc public func setIntensity(_ value: CGFloat)
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

