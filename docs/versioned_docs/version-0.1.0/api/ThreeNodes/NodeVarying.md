---
title: "NodeVarying"
sidebar_label: "NodeVarying"
description: "Describes an interpolated varying passed between stages."
---

```swift title="Declaration"
public struct NodeVarying: Sendable, Equatable
```

Describes an interpolated varying passed between stages.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String, count: Int? = nil)
```

Creates a varying description.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The varying name in the shader.

### type

```swift title="Declaration"
public var type: String
```

The varying type.

### count

```swift title="Declaration"
public var count: Int?
```

The array count for array varyings.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

