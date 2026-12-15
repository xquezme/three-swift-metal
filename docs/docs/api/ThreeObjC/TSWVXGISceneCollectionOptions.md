---
title: "TSWVXGISceneCollectionOptions"
sidebar_label: "TSWVXGISceneCollectionOptions"
description: "Public class TSWVXGISceneCollectionOptions in ThreeObjC."
---

```swift title="Declaration"
public class TSWVXGISceneCollectionOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithBounds:layers:exclude:subVoxelSize:maxEdge:minOpacity:) public init(
    bounds: TSWBox3,
    layers: TSWLayers,
    exclude: [TSWObject3D],
    subVoxelSize: CGFloat,
    maxEdge: CGFloat,
    minOpacity: CGFloat,
)
```

## Properties

### bounds

```swift title="Declaration"
@objc public var bounds: TSWBox3
```

### layers

```swift title="Declaration"
@objc public var layers: TSWLayers
```

### exclude

```swift title="Declaration"
@objc public var exclude: [TSWObject3D]
```

### subVoxelSize

```swift title="Declaration"
@objc public var subVoxelSize: CGFloat
```

### maxEdge

```swift title="Declaration"
@objc public var maxEdge: CGFloat
```

### minOpacity

```swift title="Declaration"
@objc public var minOpacity: CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

