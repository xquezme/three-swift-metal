---
title: "TSWFontLoader"
sidebar_label: "TSWFontLoader"
description: "Public class TSWFontLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFontLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWFont) -> Void, onError: @escaping (NSError) -> Void)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ text: String) throws -> TSWFont
```

### parseDictionary

```swift title="Declaration"
@objc(parseDictionary:error:) public func parseDictionary(_ data: [String: Any]) throws -> TSWFont
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

