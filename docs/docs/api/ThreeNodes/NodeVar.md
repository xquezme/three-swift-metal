---
title: "NodeVar"
sidebar_label: "NodeVar"
description: "Describes a generated shader variable."
---

```swift title="Declaration"
public struct NodeVar: Sendable, Equatable
```

Describes a generated shader variable.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The variable name in the shader.

### type

```swift title="Declaration"
public var type: String
```

The variable type.

### count

```swift title="Declaration"
public var count: Int?
```

The array count for array variables.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

