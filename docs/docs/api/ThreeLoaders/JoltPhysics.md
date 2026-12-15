---
title: "JoltPhysics"
sidebar_label: "JoltPhysics"
description: "Native equivalent of the WebXR physics JoltPhysics simulation."
---

```swift title="Declaration"
public final class JoltPhysics
```

Native equivalent of the WebXR physics `JoltPhysics` simulation.

## Initializers

### init

```swift title="Declaration"
public init(gravity: Vector3 = Vector3(0, -9.8, 0))
```

## Methods

### create

```swift title="Declaration"
public static func create(gravity: Vector3 = Vector3(0, -9.8, 0)) async -> JoltPhysics
```

### addScene

```swift title="Declaration"
public func addScene(_ scene: Object3D)
```

### addMesh

```swift title="Declaration"
public func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0)
```

### setMeshPosition

```swift title="Declaration"
public func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0)
```

### setMeshVelocity

```swift title="Declaration"
public func setMeshVelocity(_ mesh: Mesh, _ velocity: Vector3, _ index: Int = 0)
```

### step

```swift title="Declaration"
public func step(_ deltaTime: CGFloat)
```

### dispose

```swift title="Declaration"
public func dispose()
```

Defined in `Sources/ThreeLoaders/Core/NativePhysicsAdapters.swift` and module `ThreeLoaders`.

