---
title: "TSWGPUComputationRenderer"
sidebar_label: "TSWGPUComputationRenderer"
description: "Public class TSWGPUComputationRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGPUComputationRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithSizeX:sizeY:renderer:) public init(sizeX: Int, sizeY: Int, renderer: TSWOffscreenRenderer)
```

## Properties

### sizeX

```swift title="Declaration"
@objc public var sizeX: Int
```

### sizeY

```swift title="Declaration"
@objc public var sizeY: Int
```

### variableCount

```swift title="Declaration"
@objc public var variableCount: Int
```

### currentTextureIndex

```swift title="Declaration"
@objc public var currentTextureIndex: Int
```

### error

```swift title="Declaration"
@objc public var error: String?
```

## Methods

### addVariable

```swift title="Declaration"
@objc(addVariableName:fragmentShader:texture:) public func addVariable(
    _ name: String,
    _ fragmentShader: String,
    _ texture: TSWDataTexture?,
) -> TSWGPUComputationVariable
```

### initialize

```swift title="Declaration"
@objc public func initialize() -> String?
```

### compute

```swift title="Declaration"
@objc public func compute()
```

### createTexture

```swift title="Declaration"
@objc public func createTexture() -> TSWDataTexture
```

### addResolutionDefine

```swift title="Declaration"
@objc(addResolutionDefine:) public func addResolutionDefine(_ shader: String) -> String
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWGPUComputationRenderer.swift` and module `ThreeObjC`.

