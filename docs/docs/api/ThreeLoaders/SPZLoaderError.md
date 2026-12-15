---
title: "SPZLoaderError"
sidebar_label: "SPZLoaderError"
description: "Errors thrown by SPZLoader."
---

```swift title="Declaration"
public enum SPZLoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown by `SPZLoader`.

## Enumeration Cases

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

### invalidMagic

```swift title="Declaration"
case invalidMagic
```

### unsupportedVersion

```swift title="Declaration"
case unsupportedVersion(Int)
```

### unsupportedSHDegree

```swift title="Declaration"
case unsupportedSHDegree(Int)
```

### invalidByteLength

```swift title="Declaration"
case invalidByteLength
```

### unsupportedCompression

```swift title="Declaration"
case unsupportedCompression
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeLoaders/Core/SPZLoader.swift` and module `ThreeLoaders`.

