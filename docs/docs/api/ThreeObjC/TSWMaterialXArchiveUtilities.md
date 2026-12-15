---
title: "TSWMaterialXArchiveUtilities"
sidebar_label: "TSWMaterialXArchiveUtilities"
description: "Public class TSWMaterialXArchiveUtilities in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXArchiveUtilities: NSObject
```

## Methods

### isZipBuffer

```swift title="Declaration"
@objc public static func isZipBuffer(_ data: Data) -> Bool
```

### readMtlxArchive

```swift title="Declaration"
@objc(readMtlxArchiveData:error:) public static func readMtlxArchive(_ data: Data) throws -> TSWMaterialXArchive
```

### createArchiveResolver

```swift title="Declaration"
@objc(createArchiveResolverWithFiles:) public static func createArchiveResolver(
    _ files: [String: Data]
) -> TSWMaterialXArchiveResolver
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXArchive.swift` and module `ThreeObjC`.

