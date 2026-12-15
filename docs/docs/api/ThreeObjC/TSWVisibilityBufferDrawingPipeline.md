---
title: "TSWVisibilityBufferDrawingPipeline"
sidebar_label: "TSWVisibilityBufferDrawingPipeline"
description: "Public class TSWVisibilityBufferDrawingPipeline in ThreeObjC."
---

```swift title="Declaration"
public class TSWVisibilityBufferDrawingPipeline: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithLodThreshold:shadowLodThreshold:maxRasterSize:debug:occlusionCulling:) public init(
    lodThreshold: CGFloat,
    shadowLodThreshold: CGFloat,
    maxRasterSize: Int,
    debug: Bool,
    occlusionCulling: Bool,
)
```

## Properties

### MAX_TRIANGLES

```swift title="Declaration"
@objc public static var MAX_TRIANGLES: Int
```

### MAX_VISIBILITY_INSTANCES

```swift title="Declaration"
@objc public static var MAX_VISIBILITY_INSTANCES: Int
```

### MAX_HW_TRIANGLES

```swift title="Declaration"
@objc public static var MAX_HW_TRIANGLES: Int
```

### isVisibilityBufferDrawingPipeline

```swift title="Declaration"
@objc public var isVisibilityBufferDrawingPipeline: Bool
```

### maxRasterSize

```swift title="Declaration"
@objc public var maxRasterSize: Int
```

### maxInstances

```swift title="Declaration"
@objc public var maxInstances: Int
```

## Methods

### createView

```swift title="Declaration"
@objc(createViewWidth:height:occlusion:) public func createView(
    width: Int,
    height: Int,
    occlusion: Bool,
) -> TSWVisibilityBufferView
```

### resolve

```swift title="Declaration"
@objc(resolve:instanceColors:clearColor:debug:) public func resolve(
    _ view: TSWVisibilityBufferView,
    instanceColors: [TSWColor],
    clearColor: TSWColor,
    debug: Bool,
) -> TSWMeshletRenderResult
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

