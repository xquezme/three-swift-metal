---
title: "ComputeBindingDescription"
sidebar_label: "ComputeBindingDescription"
description: "A storage buffer or texture binding used by a compute program."
---

```swift title="Declaration"
public struct ComputeBindingDescription: Sendable, Equatable
```

A storage buffer or texture binding used by a compute program.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The MSL parameter name.

### index

```swift title="Declaration"
public let index: Int
```

The binding index.

### kind

```swift title="Declaration"
public let kind: String
```

The declared resource kind.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

