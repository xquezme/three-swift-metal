---
title: "NodeUniform"
sidebar_label: "NodeUniform"
description: "A uniform value registered by a node builder."
---

```swift title="Declaration"
public final class NodeUniform
```

A uniform value registered by a node builder.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String, node: Node? = nil, value: Any)
```

Creates a node uniform.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The uniform name in the shader.

### type

```swift title="Declaration"
public var type: String
```

The node type.

### node

```swift title="Declaration"
public var node: Node?
```

The node that owns the value.

### value

```swift title="Declaration"
public var value: Any
```

The current value.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

