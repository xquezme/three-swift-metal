---
title: "WebGLNodeCachedProgram"
sidebar_label: "WebGLNodeCachedProgram"
description: "A cached native node program entry."
---

```swift title="Declaration"
public final class WebGLNodeCachedProgram
```

A cached native node program entry.

## Initializers

### init

```swift title="Declaration"
public init(
    programKey: AnyHashable,
    builder: NodeBuilder,
    program: WebGLNodeProgram?,
    uniformsGroups: [UniformsGroup],
    uniforms: [String: NodeUniform],
    uniformsList: [String],
    updateNodes: [Node],
    outputNode: Node?,
    fogNode: WebGLNodeFogNode?,
    environmentNode: WebGLNodeEnvironmentNode?,
    lightsNode: WebGLNodeLightsNode?,
)
```

Creates a cached program entry.

## Properties

### programKey

```swift title="Declaration"
public let programKey: AnyHashable
```

The program cache key.

### builder

```swift title="Declaration"
public let builder: NodeBuilder
```

The builder that created the program.

### program

```swift title="Declaration"
public let program: WebGLNodeProgram?
```

The native node program wrapper.

### uniformsGroups

```swift title="Declaration"
public let uniformsGroups: [UniformsGroup]
```

The uniform groups created for the program.

### uniforms

```swift title="Declaration"
public var uniforms: [String: NodeUniform]
```

The node uniforms used by the program.

### uniformsList

```swift title="Declaration"
public var uniformsList: [String]
```

The uniform order list.

### updateNodes

```swift title="Declaration"
public let updateNodes: [Node]
```

The nodes updated when the program renders.

### outputNode

```swift title="Declaration"
public let outputNode: Node?
```

The material output node.

### fogNode

```swift title="Declaration"
public let fogNode: WebGLNodeFogNode?
```

The scene fog node.

### environmentNode

```swift title="Declaration"
public let environmentNode: WebGLNodeEnvironmentNode?
```

The scene environment node.

### lightsNode

```swift title="Declaration"
public let lightsNode: WebGLNodeLightsNode?
```

The scene lights node.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

