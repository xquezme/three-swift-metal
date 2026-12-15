---
title: "SnapshotComparison"
sidebar_label: "SnapshotComparison"
description: "Public struct SnapshotComparison in ThreeSnapshotTesting."
---

```swift title="Declaration"
public struct SnapshotComparison: Sendable, Equatable
```

## Properties

### passes

```swift title="Declaration"
public let passes: Bool
```

### imageSizeMatches

```swift title="Declaration"
public let imageSizeMatches: Bool
```

### mismatchedPixels

```swift title="Declaration"
public let mismatchedPixels: Int
```

### totalPixels

```swift title="Declaration"
public let totalPixels: Int
```

### maxObservedChannelDelta

```swift title="Declaration"
public let maxObservedChannelDelta: UInt8
```

### meanAbsoluteError

```swift title="Declaration"
public let meanAbsoluteError: Double
```

### mismatchedPixelFraction

```swift title="Declaration"
public var mismatchedPixelFraction: Double
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotComparator.swift` and module `ThreeSnapshotTesting`.

