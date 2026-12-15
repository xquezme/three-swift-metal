---
title: "XRControllerModel"
sidebar_label: "XRControllerModel"
description: "A controller model group with motion controller and environment map support."
---

```swift title="Declaration"
public final class XRControllerModel: Group
```

A controller model group with motion controller and environment map support.

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### motionController

```swift title="Declaration"
public var motionController: XRControllerMotionController?
```

The active motion controller, or `nil` when disconnected.

### envMap

```swift title="Declaration"
public var envMap: Texture?
```

The controller environment map.

## Methods

### setEnvironmentMap

```swift title="Declaration"
public func setEnvironmentMap(_ map: Texture?) -> XRControllerModel
```

Sets the environment map on all mesh materials in the controller model.

Defined in `Sources/ThreeLoaders/XR/XRControllerModelFactory.swift` and module `ThreeLoaders`.

