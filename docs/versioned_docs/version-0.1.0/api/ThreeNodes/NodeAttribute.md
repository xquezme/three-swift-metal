---
title: "NodeAttribute"
sidebar_label: "NodeAttribute"
description: "Describes a vertex attribute consumed by a shader."
---

```swift title="Declaration"
public struct NodeAttribute: Sendable, Equatable
```

Describes a vertex attribute consumed by a shader.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String)
```

Creates an attribute description.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The attribute name in the shader.

### type

```swift title="Declaration"
public var type: String
```

The attribute type.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

