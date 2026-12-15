---
title: "WebGLNodeBufferAttribute"
sidebar_label: "WebGLNodeBufferAttribute"
description: "An attribute added to a geometry by a node build."
---

```swift title="Declaration"
public struct WebGLNodeBufferAttribute
```

An attribute added to a geometry by a node build.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The geometry attribute name.

### node

```swift title="Declaration"
public let node: Node?
```

The node that owns the attribute.

### attribute

```swift title="Declaration"
public let attribute: (any GeometryAttribute)?
```

The attribute data.

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

