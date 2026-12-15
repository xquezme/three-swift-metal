---
title: "TSWXRControllerModelLoader"
sidebar_label: "TSWXRControllerModelLoader"
description: "Public class TSWXRControllerModelLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWXRControllerModelLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping (String, @escaping (TSWObject3D?, NSError?) -> Void) -> Void)
```

## Methods

### loadModel

```swift title="Declaration"
public func loadModel(at path: String, completion: @escaping (TSWObject3D?, NSError?) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

