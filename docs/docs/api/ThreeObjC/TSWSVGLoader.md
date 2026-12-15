---
title: "TSWSVGLoader"
sidebar_label: "TSWSVGLoader"
description: "Public class TSWSVGLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSVGLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### defaultDPI

```swift title="Declaration"
@objc public var defaultDPI: CGFloat
```

### defaultUnit

```swift title="Declaration"
@objc public var defaultUnit: String
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWSVGResult) -> Void, onError: @escaping (NSError) -> Void)
```

### parseText

```swift title="Declaration"
@objc(parseText:error:) public func parseText(_ text: String) throws -> TSWSVGResult
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWSVGResult
```

### createShapes

```swift title="Declaration"
@objc(createShapes:) public static func createShapes(_ shapePath: TSWShapePath) -> [TSWShape]
```

### createFillMaterial

```swift title="Declaration"
@objc(createFillMaterial:) public static func createFillMaterial(_ shapePath: TSWShapePath) -> TSWMaterial?
```

### createStrokeMaterial

```swift title="Declaration"
@objc(createStrokeMaterial:) public static func createStrokeMaterial(_ shapePath: TSWShapePath) -> TSWMaterial?
```

### getStrokeStyle

```swift title="Declaration"
public static func getStrokeStyle(
    width: CGFloat,
    color: String,
    lineJoin: String,
    lineCap: String,
    miterLimit: CGFloat,
) -> TSWSVGStrokeStyle
```

### pointsToStroke

```swift title="Declaration"
public static func pointsToStroke(
    _ points: [TSWVector2],
    style: TSWSVGStrokeStyle,
    arcDivisions: CGFloat,
    minDistance: CGFloat,
) -> TSWBufferGeometry?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

