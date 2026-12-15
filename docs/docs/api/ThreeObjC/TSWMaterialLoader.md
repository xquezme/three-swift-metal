---
title: "TSWMaterialLoader"
sidebar_label: "TSWMaterialLoader"
description: "Public class TSWMaterialLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### textures

```swift title="Declaration"
@objc public var textures: [String: TSWTexture]
```

## Methods

### setTextures

```swift title="Declaration"
@objc(setTexturesWithValue:) @discardableResult public func setTextures(
    _ value: [String: TSWTexture]
) -> TSWMaterialLoader
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWMaterial) -> Void, onError: @escaping (NSError) -> Void)
```

### parseJSON

```swift title="Declaration"
@objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWMaterial
```

### createMaterialFromType

```swift title="Declaration"
@objc(createMaterialFromType:) public func createMaterialFromType(_ type: String) -> TSWMaterial
```

### createMaterialFromType (2)

```swift title="Declaration"
@objc(createMaterialFromTypeStatic:) public static func createMaterialFromType(_ type: String) -> TSWMaterial
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

