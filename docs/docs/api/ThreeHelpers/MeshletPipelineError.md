---
title: "MeshletPipelineError"
sidebar_label: "MeshletPipelineError"
description: "Errors thrown by the meshlet pipeline helpers."
---

```swift title="Declaration"
public enum MeshletPipelineError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown by the meshlet pipeline helpers.

## Enumeration Cases

### missingPosition

```swift title="Declaration"
case missingPosition
```

The geometry has no position attribute.

### missingNormal

```swift title="Declaration"
case missingNormal
```

The geometry has no normal attribute.

### invalidIndex

```swift title="Declaration"
case invalidIndex(Int)
```

The geometry index is out of range.

### invalidGroup

```swift title="Declaration"
case invalidGroup
```

A group range is invalid.

### invalidConfiguration

```swift title="Declaration"
case invalidConfiguration(String)
```

A configuration value is invalid.

### tooManyInstances

```swift title="Declaration"
case tooManyInstances(Int)
```

The scene has too many instances for the visibility buffer.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

