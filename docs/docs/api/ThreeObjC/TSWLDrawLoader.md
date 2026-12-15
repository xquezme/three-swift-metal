---
title: "TSWLDrawLoader"
sidebar_label: "TSWLDrawLoader"
description: "Public class TSWLDrawLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLDrawLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### materials

```swift title="Declaration"
@objc public var materials: [TSWMaterial]
```

### materialLibrary

```swift title="Declaration"
@objc public var materialLibrary: [String: TSWMaterial]
```

### smoothNormals

```swift title="Declaration"
@objc public var smoothNormals: Bool
```

### partsLibraryPath

```swift title="Declaration"
@objc public var partsLibraryPath: String
```

### fileMap

```swift title="Declaration"
@objc public var fileMap: [String: String]
```

### missingColorMaterial

```swift title="Declaration"
@objc public var missingColorMaterial: TSWMaterial
```

### missingEdgeColorMaterial

```swift title="Declaration"
@objc public var missingEdgeColorMaterial: TSWMaterial
```

## Methods

### setPartsLibraryPath

```swift title="Declaration"
@objc(setPartsLibraryPathWithValue:) @discardableResult public func setPartsLibraryPath(
    _ path: String
) -> TSWLDrawLoader
```

### setFileMap

```swift title="Declaration"
@objc(setFileMapWithValue:) @discardableResult public func setFileMap(_ map: [String: String]) -> TSWLDrawLoader
```

### setMaterials

```swift title="Declaration"
@objc(setMaterialsWithValue:) @discardableResult public func setMaterials(
    _ materials: [TSWMaterial]
) -> TSWLDrawLoader
```

### addMaterials

```swift title="Declaration"
@objc(addMaterials:) @discardableResult public func addMaterials(_ materials: [TSWMaterial]) -> TSWLDrawLoader
```

### clearMaterials

```swift title="Declaration"
@objc @discardableResult public func clearMaterials() -> TSWLDrawLoader
```

### addMaterial

```swift title="Declaration"
public func addMaterial(_ material: TSWMaterial, name: String?, code: String?) -> TSWLDrawLoader
```

### addDefaultMaterials

```swift title="Declaration"
@objc @discardableResult public func addDefaultMaterials() -> TSWLDrawLoader
```

### getMaterial

```swift title="Declaration"
@objc(getMaterial:) public func getMaterial(_ colorCode: String) -> TSWMaterial?
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

