---
title: "TSWLUTCubeLoader"
sidebar_label: "TSWLUTCubeLoader"
description: "Public class TSWLUTCubeLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLUTCubeLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: Int
```

## Methods

### setType

```swift title="Declaration"
@objc(setTypeWithValue:) @discardableResult public func setType(_ type: Int) -> TSWLUTCubeLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(
    _ url: String,
    onLoad: @escaping (TSWLUTCubeResult) -> Void,
    onError: @escaping (NSError) -> Void,
)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ input: String) throws -> TSWLUTCubeResult
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

