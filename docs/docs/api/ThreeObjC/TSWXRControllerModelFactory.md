---
title: "TSWXRControllerModelFactory"
sidebar_label: "TSWXRControllerModelFactory"
description: "Public class TSWXRControllerModelFactory in ThreeObjC."
---

```swift title="Declaration"
public final class TSWXRControllerModelFactory: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### path

```swift title="Declaration"
@objc public var path: String
```

## Methods

### setPath

```swift title="Declaration"
@objc public func setPath(_ path: String) -> TSWXRControllerModelFactory
```

### createControllerModel

```swift title="Declaration"
@objc(createControllerModelController:) public func createControllerModel(
    controller: TSWObject3D
) -> TSWXRControllerModel
```

Defined in `Sources/ThreeObjC/XR/TSWXRControllerModelFactory.swift` and module `ThreeObjC`.

