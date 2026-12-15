---
title: "TSWDRACOExporter"
sidebar_label: "TSWDRACOExporter"
description: "Public class TSWDRACOExporter in ThreeObjC."
---

```swift title="Declaration"
public final class TSWDRACOExporter: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### meshEdgebreakerEncoding

```swift title="Declaration"
@objc public static var meshEdgebreakerEncoding: Int
```

### meshSequentialEncoding

```swift title="Declaration"
@objc public static var meshSequentialEncoding: Int
```

### pointCloud

```swift title="Declaration"
@objc public static var pointCloud: Int
```

### triangularMesh

```swift title="Declaration"
@objc public static var triangularMesh: Int
```

### pointCloudEncoding

```swift title="Declaration"
@objc public static var pointCloudEncoding: Int
```

### invalid

```swift title="Declaration"
@objc public static var invalid: Int
```

### position

```swift title="Declaration"
@objc public static var position: Int
```

### normal

```swift title="Declaration"
@objc public static var normal: Int
```

### color

```swift title="Declaration"
@objc public static var color: Int
```

### texCoord

```swift title="Declaration"
@objc public static var texCoord: Int
```

### generic

```swift title="Declaration"
@objc public static var generic: Int
```

## Methods

### parseAsync

```swift title="Declaration"
public func parseAsync(
    _ object: TSWObject3D,
    options: TSWDRACOExporterOptions,
    completion: @escaping (Data?, NSError?) -> Void,
)
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(_ object: TSWObject3D, completion: @escaping (Data?, NSError?) -> Void)
```

### parseAndReturnError

```swift title="Declaration"
@objc(parseAndReturnError:) public func parseAndReturnError() throws -> Data
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

