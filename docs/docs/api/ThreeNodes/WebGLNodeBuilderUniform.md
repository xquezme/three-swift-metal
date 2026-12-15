---
title: "WebGLNodeBuilderUniform"
sidebar_label: "WebGLNodeBuilderUniform"
description: "A uniform entry produced by a native node build."
---

```swift title="Declaration"
public struct WebGLNodeBuilderUniform
```

A uniform entry produced by a native node build.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The uniform field name.

### type

```swift title="Declaration"
public let type: String
```

The node type.

### stage

```swift title="Declaration"
public let stage: NodeShaderStage
```

The shader stage.

### node

```swift title="Declaration"
public let node: NodeUniform?
```

The backing node uniform, or `nil` for a built-in field.

### uniformNode

```swift title="Declaration"
public let uniformNode: UniformNode?
```

The backing uniform node, or `nil` for a built-in field.

### nodeUniform

```swift title="Declaration"
public var nodeUniform: NodeUniform?
```

Three.js-compatible alias for `node`.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

