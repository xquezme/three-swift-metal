---
title: "NodeCode"
sidebar_label: "NodeCode"
description: "Injected native shader code registered with a node builder."
---

```swift title="Declaration"
public struct NodeCode: Sendable, Equatable
```

Injected native shader code registered with a node builder.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String, code: String = "")
```

Creates a code entry.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The code name.

### type

```swift title="Declaration"
public let type: String
```

The node type produced by the code.

### code

```swift title="Declaration"
public var code: String
```

The native shader source.

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

