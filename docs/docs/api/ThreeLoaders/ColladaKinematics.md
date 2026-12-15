---
title: "ColladaKinematics"
sidebar_label: "ColladaKinematics"
description: "Runtime kinematics state for a composed Collada document."
---

```swift title="Declaration"
public final class ColladaKinematics
```

Runtime kinematics state for a composed Collada document.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty kinematics state.

## Properties

### joints

```swift title="Declaration"
public var joints: [String: ColladaKinematicsJoint]?
```

The model joints keyed by joint index.

## Methods

### getJointValue

```swift title="Declaration"
public func getJointValue(_ jointIndex: String) -> CGFloat?
```

Returns the current value of a joint.

### setJointValue

```swift title="Declaration"
public func setJointValue(_ jointIndex: String, _ value: CGFloat)
```

Sets the value of a joint and updates its scene object.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

