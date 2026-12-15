---
title: "SnapshotBitmap"
sidebar_label: "SnapshotBitmap"
description: "Public struct SnapshotBitmap in ThreeSnapshotTesting."
---

```swift title="Declaration"
public struct SnapshotBitmap: Sendable, Equatable
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int, height: Int, pixels: [UInt8])
```

## Properties

### width

```swift title="Declaration"
public let width: Int
```

### height

```swift title="Declaration"
public let height: Int
```

### pixels

```swift title="Declaration"
public var pixels: [UInt8]
```

## Methods

### pixel

```swift title="Declaration"
public func pixel(x: Int, y: Int) -> SnapshotPixel
```

### setPixel

```swift title="Declaration"
public mutating func setPixel(x: Int, y: Int, _ pixel: SnapshotPixel)
```

Defined in `Sources/ThreeSnapshotTesting/SnapshotBitmap.swift` and module `ThreeSnapshotTesting`.

