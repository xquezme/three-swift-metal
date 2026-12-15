---
title: "TSWZstd"
sidebar_label: "TSWZstd"
description: "Public class TSWZstd in ThreeObjC."
---

```swift title="Declaration"
public final class TSWZstd: NSObject
```

## Methods

### decompress

```swift title="Declaration"
@objc(decompressData:error:) public static func decompress(_ data: Data) throws -> Data
```

### decompress (2)

```swift title="Declaration"
@objc(decompressData:expectedSize:error:) public static func decompress(
    _ data: Data,
    expectedSize: Int,
) throws -> Data
```

Defined in `Sources/ThreeObjC/Helpers/TSWZstd.swift` and module `ThreeObjC`.

