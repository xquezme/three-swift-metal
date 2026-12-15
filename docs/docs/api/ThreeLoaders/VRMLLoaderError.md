---
title: "VRMLLoaderError"
sidebar_label: "VRMLLoaderError"
description: "Errors thrown by VRMLLoader."
---

```swift title="Declaration"
public enum VRMLLoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown by `VRMLLoader`.

## Enumeration Cases

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

### invalidData

```swift title="Declaration"
case invalidData
```

### unsupportedFeature

```swift title="Declaration"
case unsupportedFeature(String)
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeLoaders/Models/VRMLLoader.swift` and module `ThreeLoaders`.

