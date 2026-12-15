---
title: "MeshletGeometryError"
sidebar_label: "MeshletGeometryError"
description: "Errors thrown while creating meshlet geometry data."
---

```swift title="Declaration"
public enum MeshletGeometryError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while creating meshlet geometry data.

## Enumeration Cases

### missingPosition

```swift title="Declaration"
case missingPosition
```

### invalidGroup

```swift title="Declaration"
case invalidGroup
```

### invalidIndex

```swift title="Declaration"
case invalidIndex
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeHelpers/Pipeline/MeshletGeometryUtils.swift` and module `ThreeHelpers`.

