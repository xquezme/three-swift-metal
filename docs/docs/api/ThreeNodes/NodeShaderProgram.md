---
title: "NodeShaderProgram"
sidebar_label: "NodeShaderProgram"
description: "The generated Metal shader program for a node material."
---

```swift title="Declaration"
public struct NodeShaderProgram
```

The generated Metal shader program for a node material.

## Properties

### source

```swift title="Declaration"
public let source: String
```

The complete MSL source for both stages.

### vertexFunction

```swift title="Declaration"
public let vertexFunction: String
```

The vertex function name.

### fragmentFunction

```swift title="Declaration"
public let fragmentFunction: String
```

The fragment function name.

### uniforms

```swift title="Declaration"
public let uniforms: [NodeUniformBinding]
```

The uniform bindings in declaration order.

### uniformLayout

```swift title="Declaration"
public let uniformLayout: NodeUniformLayout
```

The uniform layout.

### textures

```swift title="Declaration"
public let textures: [NodeTextureBinding]
```

The texture bindings.

### usesColorAttribute

```swift title="Declaration"
public let usesColorAttribute: Bool
```

Whether the vertex descriptor must supply a color attribute.

### errors

```swift title="Declaration"
public let errors: [NodeError]
```

Compiler diagnostics recorded while building.

## Methods

### packUniformBytes

```swift title="Declaration"
public func packUniformBytes(_ builtins: NodeBuiltinUniforms) -> [UInt8]
```

Packs the built-in and node uniform values into a constant-buffer byte array.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

