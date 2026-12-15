---
title: "SnapshotPNGError"
sidebar_label: "SnapshotPNGError"
description: "Public enum SnapshotPNGError in ThreeSnapshotTesting."
---

```swift title="Declaration"
public enum SnapshotPNGError: Error, CustomStringConvertible, Sendable
```

## Enumeration Cases

### encodingFailed

```swift title="Declaration"
case encodingFailed
```

### decodingFailed

```swift title="Declaration"
case decodingFailed
```

### contextCreationFailed

```swift title="Declaration"
case contextCreationFailed
```

### unsupportedDimensions

```swift title="Declaration"
case unsupportedDimensions(width: Int, height: Int)
```

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotPNG.swift` and module `ThreeSnapshotTesting`.

