---
title: "WebGLNodeMaterialProperties"
sidebar_label: "WebGLNodeMaterialProperties"
description: "Native material properties populated by WebGLNodesHandler.onUpdateProgram(material:program:materialProperties:)."
---

```swift title="Declaration"
public final class WebGLNodeMaterialProperties
```

Native material properties populated by `WebGLNodesHandler.onUpdateProgram(material:program:materialProperties:)`.

```js
handler.onUpdateProgram( material, program, properties );
```

```swift
let properties = WebGLNodeMaterialProperties()
handler.onUpdateProgram(material: material, program: "program", materialProperties: properties)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates empty material properties.

## Properties

### uniforms

```swift title="Declaration"
public var uniforms: [String: NodeUniform] = [:]
```

Node uniforms referenced by the active program.

### uniformsList

```swift title="Declaration"
public var uniformsList: [String] = []
```

Uniform names in program order.

### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup] = []
```

Uniform groups for the active program.

### currentProgram

```swift title="Declaration"
public var currentProgram: AnyHashable?
```

The active program key.

### program

```swift title="Declaration"
public var program: WebGLNodeProgram?
```

The active native node program.

### shaderProgram

```swift title="Declaration"
public var shaderProgram: NodeShaderProgram?
```

The active generated Metal program.

### builder

```swift title="Declaration"
public var builder: NodeBuilder?
```

The active node builder.

### needsUpdate

```swift title="Declaration"
public var needsUpdate = false
```

Whether the material requires a program update.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

