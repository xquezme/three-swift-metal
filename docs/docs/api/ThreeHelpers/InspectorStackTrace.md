---
title: "InspectorStackTrace"
sidebar_label: "InspectorStackTrace"
description: "A captured stack trace attached to a console message."
---

```swift title="Declaration"
public struct InspectorStackTrace: Sendable
```

A captured stack trace attached to a console message.

## Initializers

### init

```swift title="Declaration"
public init(frames: [String] = [])
```

Creates a stack trace from frame descriptions.

### init (2)

```swift title="Declaration"
public init(_ text: String = "")
```

Creates a stack trace from raw stack text.

## Properties

### isStackTrace

```swift title="Declaration"
public let isStackTrace = true
```

Whether the value is a stack trace.

### frames

```swift title="Declaration"
public let frames: [String]
```

The captured stack frames.

## Methods

### getError

```swift title="Declaration"
public func getError(_ message: String) -> String
```

Returns the error text for a message.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

