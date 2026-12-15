---
title: "TSWUSDComposer"
sidebar_label: "TSWUSDComposer"
description: "Public class TSWUSDComposer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWUSDComposer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(manager: TSWLoadingManager?)
```

## Properties

### manager

```swift title="Declaration"
@objc public var manager: TSWLoadingManager?
```

### imageLoader

```swift title="Declaration"
@objc public var imageLoader: TSWImageLoader
```

### textureCache

```swift title="Declaration"
@objc public var textureCache: [String: TSWTexture]
```

### texturePromiseCount

```swift title="Declaration"
@objc public var texturePromiseCount: Int
```

### specsByPath

```swift title="Declaration"
@objc public var specsByPath: [String: TSWUSDASpec]
```

### assets

```swift title="Declaration"
@objc public var assets: [String: Any]
```

### externalVariantSelections

```swift title="Declaration"
@objc public var externalVariantSelections: [String: String]
```

### basePath

```swift title="Declaration"
@objc public var basePath: String
```

## Methods

### compose

```swift title="Declaration"
public func compose(
    _ parsedData: TSWUSDAParsedData,
    assets: [String: Any],
    variantSelections: [String: String],
    basePath: String,
) -> TSWGroup
```

### applyTransform

```swift title="Declaration"
public func applyTransform(
    _ object: TSWObject3D,
    fields: TSWUSDASpecFields,
    attrs: [String: TSWUSDAFieldValue],
)
```

### resolveAttributeValue

```swift title="Declaration"
public func resolveAttributeValue(atPath path: String) -> TSWUSDAFieldValue?
```

### getAttributes

```swift title="Declaration"
public func getAttributes(_ path: String) -> [String: TSWUSDAFieldValue]
```

### getMaterialBindingSpec

```swift title="Declaration"
public func getMaterialBindingSpec(_ primPath: String) -> TSWUSDASpec?
```

### getMaterialBindingTarget

```swift title="Declaration"
public func getMaterialBindingTarget(_ primPath: String) -> String?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

