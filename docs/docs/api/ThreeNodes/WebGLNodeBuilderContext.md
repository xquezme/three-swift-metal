---
title: "WebGLNodeBuilderContext"
sidebar_label: "WebGLNodeBuilderContext"
description: "Builder context callbacks used by node materials."
---

```swift title="Declaration"
public final class WebGLNodeBuilderContext
```

Builder context callbacks used by node materials.

```js
builder.context.getOutput = getOutputCallback;
```

```swift
builder.context.getOutput = { node in outputNode }
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a context.

## Properties

### getOutput

```swift title="Declaration"
public var getOutput: ((Node) -> Node)?
```

Converts a material output node into a renderer output node.

### modelViewMatrix

```swift title="Declaration"
public var modelViewMatrix: Any?
```

An optional model-view matrix override used for observer detection.

### modelNormalViewMatrix

```swift title="Declaration"
public var modelNormalViewMatrix: Any?
```

An optional model-normal-view matrix override used for observer detection.

### getAO

```swift title="Declaration"
public var getAO: Any?
```

An optional ambient occlusion callback used for observer detection.

### getShadow

```swift title="Declaration"
public var getShadow: Any?
```

An optional shadow callback used for observer detection.

### getGI

```swift title="Declaration"
public var getGI: Any?
```

An optional global illumination callback used for observer detection.

## Methods

### resolveOutput

```swift title="Declaration"
public func resolveOutput(_ node: Node) -> Node
```

Returns the output node or the input node when no callback is installed.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

