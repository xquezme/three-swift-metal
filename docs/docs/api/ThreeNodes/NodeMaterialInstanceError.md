---
title: "NodeMaterialInstanceError"
sidebar_label: "NodeMaterialInstanceError"
description: "An error raised by NodeMaterialInstance."
---

```swift title="Declaration"
public struct NodeMaterialInstanceError: Error, LocalizedError, Sendable, Equatable
```

An error raised by `NodeMaterialInstance`.

## Properties

### message

```swift title="Declaration"
public let message: String
```

A human-readable error description.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

### requiresNodeMaterial

```swift title="Declaration"
public static let requiresNodeMaterial = NodeMaterialInstanceError(
    "THREE.NodeMaterialInstance: The parameter must be a NodeMaterial."
)
```

The error raised when the supplied material is not a node material.

Defined in `Sources/ThreeNodes/Materials/NodeMaterialInstance.swift` and module `ThreeNodes`.

