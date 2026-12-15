---
title: "TSWNodeShaderProgram"
sidebar_label: "TSWNodeShaderProgram"
description: "Public class TSWNodeShaderProgram in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeShaderProgram: NSObject
```

## Properties

### source

```swift title="Declaration"
@objc public var source: String
```

### vertexFunction

```swift title="Declaration"
@objc public var vertexFunction: String
```

### fragmentFunction

```swift title="Declaration"
@objc public var fragmentFunction: String
```

### uniforms

```swift title="Declaration"
@objc public var uniforms: [TSWNodeUniformBinding]
```

### uniformLayout

```swift title="Declaration"
@objc public var uniformLayout: TSWNodeUniformLayout
```

### textures

```swift title="Declaration"
@objc public var textures: [TSWNodeTextureBinding]
```

### usesColorAttribute

```swift title="Declaration"
@objc public var usesColorAttribute: Bool
```

### errors

```swift title="Declaration"
@objc public var errors: [TSWNodeError]
```

## Methods

### packUniformBytes

```swift title="Declaration"
public func packUniformBytes(_ builtins: TSWNodeBuiltinUniforms) -> Data
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

