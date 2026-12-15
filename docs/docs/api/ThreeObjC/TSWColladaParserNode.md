---
title: "TSWColladaParserNode"
sidebar_label: "TSWColladaParserNode"
description: "Public class TSWColladaParserNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaParserNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String = ""
@objc public var type: String? = nil
```

### id

```swift title="Declaration"
@objc public var id: String? = nil
```

### sid

```swift title="Declaration"
@objc public var sid: String? = nil
```

### matrix

```swift title="Declaration"
@objc public var matrix: TSWMatrix4 = TSWMatrix4()
```

### nodes

```swift title="Declaration"
@objc public var nodes: [String] = []
```

### instanceCameras

```swift title="Declaration"
@objc public var instanceCameras: [String] = []
```

### instanceControllers

```swift title="Declaration"
@objc public var instanceControllers: [TSWColladaNodeInstance] = []
```

### instanceLights

```swift title="Declaration"
@objc public var instanceLights: [String] = []
```

### instanceGeometries

```swift title="Declaration"
@objc public var instanceGeometries: [TSWColladaNodeInstance] = []
```

### instanceNodes

```swift title="Declaration"
@objc public var instanceNodes: [String] = []
```

### transforms

```swift title="Declaration"
@objc public var transforms: [String: String] = [:]
```

### transformData

```swift title="Declaration"
@objc public var transformData: [String: TSWColladaTransformData] = [:]
```

### transformOrder

```swift title="Declaration"
@objc public var transformOrder: [String] = []
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

