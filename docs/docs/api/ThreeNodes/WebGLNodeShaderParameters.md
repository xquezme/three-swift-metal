---
title: "WebGLNodeShaderParameters"
sidebar_label: "WebGLNodeShaderParameters"
description: "Native shader parameters populated by WebGLNodesHandler.updateShaderParameters(builder:parameters:)."
---

```swift title="Declaration"
public final class WebGLNodeShaderParameters
```

Native shader parameters populated by `WebGLNodesHandler.updateShaderParameters(builder:parameters:)`.

```js
const parameters = {};
handler.updateShaderParameters( builder, parameters );
```

```swift
let parameters = WebGLNodeShaderParameters()
handler.updateShaderParameters(builder: builder, parameters: parameters)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates empty shader parameters.

## Properties

### program

```swift title="Declaration"
public var program: WebGLNodeProgram?
```

The native node program.

### shaderProgram

```swift title="Declaration"
public var shaderProgram: NodeShaderProgram?
```

The generated Metal program.

### metalSource

```swift title="Declaration"
public var metalSource: String = ""
/// The vertex function name.
```

The generated Metal source.

### vertexFunction

```swift title="Declaration"
public var vertexFunction: String = ""
/// The fragment function name.
```

### fragmentFunction

```swift title="Declaration"
public var fragmentFunction: String = ""
/// Node uniforms referenced by the program.
```

### uniforms

```swift title="Declaration"
public var uniforms: [String: NodeUniform] = [:]
```

### uniformsList

```swift title="Declaration"
public var uniformsList: [String] = []
```

Uniform names in program order.

### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup] = []
```

Uniform groups for the program.

### bufferAttributes

```swift title="Declaration"
public var bufferAttributes: [WebGLNodeBufferAttribute] = []
```

Geometry attributes applied from builder state.

### outputNode

```swift title="Declaration"
public var outputNode: Node?
```

The material output node.

### fogNode

```swift title="Declaration"
public var fogNode: WebGLNodeFogNode?
```

The scene fog node.

### environmentNode

```swift title="Declaration"
public var environmentNode: WebGLNodeEnvironmentNode?
```

The scene environment node.

### lightsNode

```swift title="Declaration"
public var lightsNode: WebGLNodeLightsNode?
```

The scene lights node.

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The geometry used for the build.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

