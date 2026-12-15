---
title: "TSWWebGLNodeCachedProgram"
sidebar_label: "TSWWebGLNodeCachedProgram"
description: "Public class TSWWebGLNodeCachedProgram in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeCachedProgram: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(
    programKey: String,
    builder: TSWNodeBuilder,
    program: TSWWebGLNodeProgram?,
    uniformsGroups: [TSWNodeUniformsGroup],
    uniforms: [String: TSWNodeUniform],
    uniformsList: [String],
    updateNodes: [TSWNode],
    outputNode: TSWNode?,
    fogNode: TSWWebGLNodeFogNode?,
    environmentNode: TSWWebGLNodeEnvironmentNode?,
    lightsNode: TSWWebGLNodeLightsNode?,
)
```

## Properties

### programKey

```swift title="Declaration"
@objc public var programKey: String
```

### builder

```swift title="Declaration"
@objc public var builder: TSWNodeBuilder
```

### program

```swift title="Declaration"
@objc public var program: TSWWebGLNodeProgram?
```

### uniformsGroups

```swift title="Declaration"
@objc public var uniformsGroups: [TSWNodeUniformsGroup]
```

### uniforms

```swift title="Declaration"
@objc public var uniforms: [String: TSWNodeUniform]
```

### uniformsList

```swift title="Declaration"
@objc public var uniformsList: [String]
```

### updateNodes

```swift title="Declaration"
@objc public var updateNodes: [TSWNode]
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

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

