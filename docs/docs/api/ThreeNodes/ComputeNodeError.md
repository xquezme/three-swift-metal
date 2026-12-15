---
title: "ComputeNodeError"
sidebar_label: "ComputeNodeError"
description: "Errors raised while building or executing a compute node."
---

```swift title="Declaration"
public enum ComputeNodeError: Error, LocalizedError, Sendable, Equatable
```

Errors raised while building or executing a compute node.

## Enumeration Cases

### unsupported

```swift title="Declaration"
case unsupported(String)
```

The compute graph is not supported by the selected execution path.

### invalidBinding

```swift title="Declaration"
case invalidBinding(String)
```

A storage buffer or storage texture binding is invalid.

### invalidDispatch

```swift title="Declaration"
case invalidDispatch(String)
```

The dispatch configuration is invalid.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized error description.

Defined in `Sources/ThreeNodes/Compute/ComputeNode.swift` and module `ThreeNodes`.

