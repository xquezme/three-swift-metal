---
title: "WebGLNodeBuilderUniforms"
sidebar_label: "WebGLNodeBuilderUniforms"
description: "Stage-separated uniforms collected by a node builder."
---

```swift title="Declaration"
public struct WebGLNodeBuilderUniforms
```

Stage-separated uniforms collected by a node builder.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty uniform collection.

## Properties

### vertex

```swift title="Declaration"
public var vertex: [WebGLNodeBuilderUniform] = []
```

Vertex-stage uniforms.

### fragment

```swift title="Declaration"
public var fragment: [WebGLNodeBuilderUniform] = []
```

Fragment-stage uniforms.

### all

```swift title="Declaration"
public var all: [WebGLNodeBuilderUniform]
```

Returns all entries in vertex then fragment order.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(stage: NodeShaderStage) -> [WebGLNodeBuilderUniform]
```

Returns the uniforms for the given stage.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

