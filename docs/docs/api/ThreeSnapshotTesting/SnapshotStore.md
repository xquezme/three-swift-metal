---
title: "SnapshotStore"
sidebar_label: "SnapshotStore"
description: "Public struct SnapshotStore in ThreeSnapshotTesting."
---

```swift title="Declaration"
public struct SnapshotStore: Sendable
```

## Nested Types

### Mode

```swift title="Declaration"
public struct Mode: Sendable, Equatable
```

#### Properties

##### isRecording

```swift title="Declaration"
public var isRecording: Bool
```

##### filter

```swift title="Declaration"
public var filter: String?
```

##### isCI

```swift title="Declaration"
public var isCI: Bool
```

## Properties

### root

```swift title="Declaration"
public let root: URL
```

### failureRoot

```swift title="Declaration"
public let failureRoot: URL
```

### mode

```swift title="Declaration"
public let mode: Mode
```

## Methods

### environment

```swift title="Declaration"
public static func environment() -> Mode
```

### standard

```swift title="Declaration"
public static func standard(file: StaticString = #filePath) -> SnapshotStore
```

### goldenURL

```swift title="Declaration"
public func goldenURL(module: String, name: String, file: StaticString = #filePath) -> URL
```

### verify

```swift title="Declaration"
public func verify(
    _ actual: SnapshotBitmap,
    named name: String,
    module: String,
    file: StaticString = #filePath,
    tolerance: SnapshotTolerance = SnapshotTolerance(),
) throws
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotStore.swift` and module `ThreeSnapshotTesting`.

