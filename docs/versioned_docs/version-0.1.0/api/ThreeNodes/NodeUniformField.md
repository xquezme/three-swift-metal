---
title: "NodeUniformField"
sidebar_label: "NodeUniformField"
description: "A field in the generated Metal uniform structure."
---

```swift title="Declaration"
public struct NodeUniformField: Sendable, Equatable
```

A field in the generated Metal uniform structure.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String, offset: Int, size: Int, alignment: Int)
```

Creates a uniform field description.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The field name.

### type

```swift title="Declaration"
public let type: String
```

The node type.

### offset

```swift title="Declaration"
public let offset: Int
```

The byte offset in the constant buffer.

### size

```swift title="Declaration"
public let size: Int
```

The byte size of the field.

### alignment

```swift title="Declaration"
public let alignment: Int
```

The byte alignment of the field.

Defined in `Sources/ThreeNodes/NodeBuilder.swift` and module `ThreeNodes`.

