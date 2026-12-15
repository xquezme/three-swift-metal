---
title: "TSWStorageTexture"
sidebar_label: "TSWStorageTexture"
description: "Objective-C facade for StorageTexture."
---

```swift title="Declaration"
@MainActor @objc(TSWStorageTexture) public final class TSWStorageTexture: NSObject
```

Objective-C facade for StorageTexture.

## Initializers

### init

```swift title="Declaration"
public init(_ texture: StorageTexture)
```

### init (2)

```swift title="Declaration"
@objc public init(width: Int, height: Int)
```

## Properties

### texture

```swift title="Declaration"
public let texture: StorageTexture
```

### storageWidth

```swift title="Declaration"
@objc public var storageWidth: Int
```

### storageHeight

```swift title="Declaration"
@objc public var storageHeight: Int
```

### isStorageTexture

```swift title="Declaration"
@objc public var isStorageTexture: Bool
```

### texels

```swift title="Declaration"
@objc public var texels: [CGFloat]
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

