---
title: "NodeFunctionInput"
sidebar_label: "NodeFunctionInput"
description: "Describes an input of a node function."
---

```swift title="Declaration"
public struct NodeFunctionInput: Sendable, Equatable
```

Describes an input of a node function.

## Properties

### type

```swift title="Declaration"
public var type: String
```

The input type.

### name

```swift title="Declaration"
public var name: String
```

The input name.

### count

```swift title="Declaration"
public var count: Int?
```

The array element count for array inputs.

### qualifier

```swift title="Declaration"
public var qualifier: String
```

The parameter qualifier.

### isConst

```swift title="Declaration"
public var isConst: Bool
```

Whether the parameter is constant.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

