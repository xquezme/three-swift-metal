---
title: "SnapshotComparator"
sidebar_label: "SnapshotComparator"
description: "Public enum SnapshotComparator in ThreeSnapshotTesting."
---

```swift title="Declaration"
public enum SnapshotComparator: Sendable
```

## Methods

### compare

```swift title="Declaration"
public static func compare(
    _ actual: SnapshotBitmap,
    _ expected: SnapshotBitmap,
    tolerance: SnapshotTolerance = SnapshotTolerance(),
) -> SnapshotComparison
```

### differenceImage

```swift title="Declaration"
public static func differenceImage(_ actual: SnapshotBitmap, _ expected: SnapshotBitmap) -> SnapshotBitmap
```

### makeSolid

```swift title="Declaration"
public static func makeSolid(
    width: Int,
    height: Int,
    r: UInt8,
    g: UInt8,
    b: UInt8,
    a: UInt8 = 255,
) -> SnapshotBitmap
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotComparator.swift` and module `ThreeSnapshotTesting`.

