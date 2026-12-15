---
title: "SnapshotError"
sidebar_label: "SnapshotError"
description: "Public enum SnapshotError in ThreeSnapshotTesting."
---

```swift title="Declaration"
public enum SnapshotError: Error, CustomStringConvertible, Sendable
```

## Enumeration Cases

### recordingOnCI

```swift title="Declaration"
case recordingOnCI
```

### missingGolden

```swift title="Declaration"
case missingGolden(URL)
```

### toleranceExceeded

```swift title="Declaration"
case toleranceExceeded(report: String, diffPath: String, actualPath: String, expectedPath: String)
```

### pngFailure

```swift title="Declaration"
case pngFailure(String)
```

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotStore.swift` and module `ThreeSnapshotTesting`.

