---
title: "NodeError"
sidebar_label: "NodeError"
description: "Errors raised while building a node graph."
---

```swift title="Declaration"
public struct NodeError: Error, LocalizedError, Sendable, Equatable
```

Errors raised while building a node graph.

## Initializers

### init

```swift title="Declaration"
public init(_ message: String, stackTrace: String? = nil)
```

Creates a node error.

## Properties

### message

```swift title="Declaration"
public let message: String
```

The diagnostic message.

### stackTrace

```swift title="Declaration"
public let stackTrace: String?
```

An optional stack trace captured when the error was created.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeNodes/NodeCore.swift` and module `ThreeNodes`.

