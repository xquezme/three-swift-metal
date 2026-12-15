---
title: "TSWOBJLoader"
sidebar_label: "TSWOBJLoader"
description: "Public class TSWOBJLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOBJLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseText

```swift title="Declaration"
@objc(parseText:) public func parseText(_ text: String) -> TSWGroup
```

### setMaterials

```swift title="Declaration"
@objc(setMaterials:) public func setMaterials(_ creator: TSWMaterialCreator?)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

