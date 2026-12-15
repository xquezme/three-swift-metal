---
title: "TSWProjector"
sidebar_label: "TSWProjector"
description: "Public class TSWProjector in ThreeObjC."
---

```swift title="Declaration"
public final class TSWProjector: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### projectScene

```swift title="Declaration"
@objc(projectScene:camera:sortObjects:sortElements:) public func projectScene(
    _ scene: TSWScene,
    camera: TSWPerspectiveCamera,
    sortObjects: Bool,
    sortElements: Bool,
) -> TSWProjectorRenderData
```

Defined in `Sources/ThreeObjC/Geometry/TSWConvexHullAndProjector.swift` and module `ThreeObjC`.

