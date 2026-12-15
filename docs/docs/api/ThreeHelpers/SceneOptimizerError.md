---
title: "SceneOptimizerError"
sidebar_label: "SceneOptimizerError"
description: "Errors produced by SceneOptimizer."
---

```swift title="Declaration"
public enum SceneOptimizerError: Error, LocalizedError, Sendable
```

Errors produced by `SceneOptimizer`.

## Enumeration Cases

### notImplemented

```swift title="Declaration"
case notImplemented(String)
```

The requested optimization mode is not implemented.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeHelpers/Pipeline/SceneOptimizer.swift` and module `ThreeHelpers`.

