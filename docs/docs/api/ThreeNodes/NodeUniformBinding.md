---
title: "NodeUniformBinding"
sidebar_label: "NodeUniformBinding"
description: "A uniform field binding produced by a node build."
---

```swift title="Declaration"
public struct NodeUniformBinding
```

A uniform field binding produced by a node build.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The field name in the uniform structure.

### type

```swift title="Declaration"
public let type: String
```

The node type.

### offset

```swift title="Declaration"
public let offset: Int
```

The byte offset.

### size

```swift title="Declaration"
public let size: Int
```

The byte size.

### node

```swift title="Declaration"
public let node: UniformNode?
```

The backing uniform node, or `nil` for built-in fields.

### builtinName

```swift title="Declaration"
public let builtinName: String?
```

The built-in field key, or `nil` for node-backed fields.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

