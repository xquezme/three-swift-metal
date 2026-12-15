---
title: "TSWWebGLNodeShaderParameters"
sidebar_label: "TSWWebGLNodeShaderParameters"
description: "Public class TSWWebGLNodeShaderParameters in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeShaderParameters: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### program

```swift title="Declaration"
@objc public var program: TSWWebGLNodeProgram?
```

### shaderProgram

```swift title="Declaration"
@objc public var shaderProgram: TSWNodeShaderProgram?
```

### metalSource

```swift title="Declaration"
@objc public var metalSource: String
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
@objc public var uniforms: [String: TSWNodeUniform]
```

### uniformsList

```swift title="Declaration"
@objc public var uniformsList: [String]
```

### uniformsGroups

```swift title="Declaration"
@objc public var uniformsGroups: [TSWNodeUniformsGroup]
```

### bufferAttributes

```swift title="Declaration"
@objc public var bufferAttributes: [TSWWebGLNodeBufferAttribute]
```

### outputNode

```swift title="Declaration"
@objc public var outputNode: TSWNode?
```

### fogNode

```swift title="Declaration"
@objc public var fogNode: TSWWebGLNodeFogNode?
```

### environmentNode

```swift title="Declaration"
@objc public var environmentNode: TSWWebGLNodeEnvironmentNode?
```

### lightsNode

```swift title="Declaration"
@objc public var lightsNode: TSWWebGLNodeLightsNode?
```

### geometry

```swift title="Declaration"
@objc public var geometry: TSWGeometry?
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

