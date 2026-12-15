---
title: "MaterialXArchiveError"
sidebar_label: "MaterialXArchiveError"
description: "Errors thrown while reading a MaterialX archive."
---

```swift title="Declaration"
public enum MaterialXArchiveError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while reading a MaterialX archive.

## Enumeration Cases

### invalidArchive

```swift title="Declaration"
case invalidArchive
```

### missingMtlx

```swift title="Declaration"
case missingMtlx
```

### multipleMtlx

```swift title="Declaration"
case multipleMtlx
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXArchive.swift` and module `ThreeLoaders`.

