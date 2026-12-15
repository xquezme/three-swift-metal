---
title: "TSWVXGISolidVoxelOptions"
sidebar_label: "TSWVXGISolidVoxelOptions"
description: "Public class TSWVXGISolidVoxelOptions in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGISolidVoxelOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithBoundsMin:voxelSize:gridSize:layers:exclude:) public init(
    boundsMin: TSWVector3,
    voxelSize: CGFloat,
    gridSize: TSWVector3,
    layers: TSWLayers,
    exclude: [TSWObject3D],
)
```

## Properties

### boundsMin

```swift title="Declaration"
@objc public var boundsMin: TSWVector3
```

### voxelSize

```swift title="Declaration"
@objc public var voxelSize: CGFloat
```

### gridSize

```swift title="Declaration"
@objc public var gridSize: TSWVector3
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

### exclude

```swift title="Declaration"
@objc public var exclude: [TSWObject3D]
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

