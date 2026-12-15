---
title: "TSWClusteredLightsNode"
sidebar_label: "TSWClusteredLightsNode"
description: "Public class TSWClusteredLightsNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWClusteredLightsNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithMaxLights:tileSize:zSlices:maxLightsPerCluster:) public init(
    maxLights: Int,
    tileSize: Int,
    zSlices: Int,
    maxLightsPerCluster: Int,
)
```

## Properties

### type

```swift title="Declaration"
@objc public static var type: String
```

### isClusteredLightsNode

```swift title="Declaration"
@objc public var isClusteredLightsNode: Bool
```

### maxLights

```swift title="Declaration"
@objc public var maxLights: Int
```

### tileSize

```swift title="Declaration"
@objc public var tileSize: Int
```

### zSlices

```swift title="Declaration"
@objc public var zSlices: Int
```

### maxLightsPerCluster

```swift title="Declaration"
@objc public var maxLightsPerCluster: Int
```

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera?
```

### gridDimensions

```swift title="Declaration"
@objc public var gridDimensions: TSWVector2
```

### bufferSize

```swift title="Declaration"
@objc public var bufferSize: TSWVector2
```

### clusterCount

```swift title="Declaration"
@objc public var clusterCount: Int
```

### lightCount

```swift title="Declaration"
@objc public var lightCount: Int
```

### cameraNear

```swift title="Declaration"
@objc public var cameraNear: CGFloat
```

### cameraFar

```swift title="Declaration"
@objc public var cameraFar: CGFloat
```

### clusteredLights

```swift title="Declaration"
@objc public var clusteredLights: [TSWLight]
```

### materialLights

```swift title="Declaration"
@objc public var materialLights: [TSWLight]
```

### lightsTexture

```swift title="Declaration"
@objc public var lightsTexture: TSWDataTexture
```

### zSliceRangesTexture

```swift title="Declaration"
@objc public var zSliceRangesTexture: TSWDataTexture
```

### clusterLightIndexTexture

```swift title="Declaration"
@objc public var clusterLightIndexTexture: TSWDataTexture
```

## Methods

### setLights

```swift title="Declaration"
@objc(setLights:) @discardableResult public func setLights(_ lights: [TSWLight]) -> TSWClusteredLightsNode
```

### getBuiltinLights

```swift title="Declaration"
@objc(getBuiltinLights) public func getBuiltinLights() -> [TSWLight]
```

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) @discardableResult public func setSize(
    width: CGFloat,
    height: CGFloat,
) -> TSWClusteredLightsNode
```

### updateSize

```swift title="Declaration"
@objc(updateSize) public func updateSize()
```

### updateLightsData

```swift title="Declaration"
@objc(updateLightsDataCamera:near:far:) @discardableResult public func updateLightsData(
    camera: TSWCamera?,
    near: NSNumber?,
    far: NSNumber?,
) -> TSWClusteredLightsNode
```

### getLightData

```swift title="Declaration"
@objc(getLightDataIndex:row:) public func getLightData(index: Int, row: Int) -> TSWVector4
```

### getClusterLightIndex

```swift title="Declaration"
@objc(getClusterLightIndexClusterIndex:slot:) public func getClusterLightIndex(clusterIndex: Int, slot: Int) -> Int
```

### getClusterLightCount

```swift title="Declaration"
@objc(getClusterLightCountClusterIndex:) public func getClusterLightCount(clusterIndex: Int) -> Int
```

### disposeResources

```swift title="Declaration"
@objc(disposeResources) public func disposeResources()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

