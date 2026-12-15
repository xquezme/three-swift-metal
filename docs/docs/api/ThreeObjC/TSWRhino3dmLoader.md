---
title: "TSWRhino3dmLoader"
sidebar_label: "TSWRhino3dmLoader"
description: "Public class TSWRhino3dmLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRhino3dmLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### libraryPath

```swift title="Declaration"
@objc public var libraryPath: String
```

### url

```swift title="Declaration"
@objc public var url: String
```

### workerLimit

```swift title="Declaration"
@objc public var workerLimit: Int
```

### subdivisionLevel

```swift title="Declaration"
@objc public var subdivisionLevel: Int
```

### materials

```swift title="Declaration"
@objc public var materials: [TSWMaterial]
```

### warnings

```swift title="Declaration"
@objc public var warnings: [Any]
```

## Methods

### setLibraryPath

```swift title="Declaration"
@objc(setLibraryPathWithValue:) @discardableResult public func setLibraryPath(_ path: String) -> TSWRhino3dmLoader
```

### setWorkerLimit

```swift title="Declaration"
@objc(setWorkerLimitWithValue:) @discardableResult public func setWorkerLimit(_ limit: Int) -> TSWRhino3dmLoader
```

### setSubdivisionLevel

```swift title="Declaration"
@objc(setSubdivisionLevelWithValue:) @discardableResult public func setSubdivisionLevel(
    _ level: Int
) -> TSWRhino3dmLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWObject3D) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWObject3D
```

### debug

```swift title="Declaration"
@objc public func debug()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

