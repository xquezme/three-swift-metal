---
title: "ColladaLibrary"
sidebar_label: "ColladaLibrary"
description: "The parsed Collada libraries."
---

```swift title="Declaration"
public struct ColladaLibrary: Sendable, Equatable
```

The parsed Collada libraries.

## Properties

### animations

```swift title="Declaration"
public var animations: [String: ColladaAnimation] = [:]
```

Animations keyed by identifier.

### clips

```swift title="Declaration"
public var clips: [String: ColladaAnimationClip] = [:]
```

Animation clips keyed by identifier.

### controllers

```swift title="Declaration"
public var controllers: [String: ColladaController] = [:]
```

Controllers keyed by identifier.

### images

```swift title="Declaration"
public var images: [String: ColladaImage] = [:]
```

Images keyed by identifier.

### effects

```swift title="Declaration"
public var effects: [String: ColladaEffect] = [:]
```

Effects keyed by identifier.

### materials

```swift title="Declaration"
public var materials: [String: ColladaMaterial] = [:]
```

Materials keyed by identifier.

### cameras

```swift title="Declaration"
public var cameras: [String: ColladaCamera] = [:]
```

Cameras keyed by identifier.

### lights

```swift title="Declaration"
public var lights: [String: ColladaLight] = [:]
```

Lights keyed by identifier.

### geometries

```swift title="Declaration"
public var geometries: [String: ColladaGeometry] = [:]
```

Geometries keyed by identifier.

### nodes

```swift title="Declaration"
public var nodes: [String: ColladaParserNode] = [:]
```

Nodes keyed by identifier.

### visualScenes

```swift title="Declaration"
public var visualScenes: [String: ColladaVisualScene] = [:]
```

Visual scenes keyed by identifier.

### kinematicsModels

```swift title="Declaration"
public var kinematicsModels: [String: ColladaKinematicsModel] = [:]
```

Kinematics models keyed by identifier.

### physicsModels

```swift title="Declaration"
public var physicsModels: [String: ColladaPhysicsModel] = [:]
```

Physics models keyed by identifier.

### kinematicsScenes

```swift title="Declaration"
public var kinematicsScenes: [String: ColladaKinematicsScene] = [:]
```

Kinematics scenes keyed by scene URL identifier.

### joints

```swift title="Declaration"
public var joints: [String: ColladaKinematicsJoint] = [:]
```

Joints keyed by identifier.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

