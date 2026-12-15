---
title: "SnapshotTolerance"
sidebar_label: "SnapshotTolerance"
description: "Public struct SnapshotTolerance in ThreeSnapshotTesting."
---

```swift title="Declaration"
public struct SnapshotTolerance: Sendable, Equatable
```

## Initializers

### init

```swift title="Declaration"
public init(
    maxChannelDelta: UInt8 = 2,
    maxMismatchedPixelFraction: Double = 0.005,
    maxMeanAbsoluteError: Double = 0.002
)
```

## Properties

### maxChannelDelta

```swift title="Declaration"
public var maxChannelDelta: UInt8
```

### maxMismatchedPixelFraction

```swift title="Declaration"
public var maxMismatchedPixelFraction: Double
```

### maxMeanAbsoluteError

```swift title="Declaration"
public var maxMeanAbsoluteError: Double
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotTolerance.swift` and module `ThreeSnapshotTesting`.

