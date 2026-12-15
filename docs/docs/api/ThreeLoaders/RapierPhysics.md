---
title: "RapierPhysics"
sidebar_label: "RapierPhysics"
description: "Native equivalent of the WebXR physics RapierPhysics simulation."
---

```swift title="Declaration"
public final class RapierPhysics
```

Native equivalent of the WebXR physics `RapierPhysics` simulation.

## Initializers

### init

```swift title="Declaration"
public init(gravity: Vector3 = Vector3(0, -9.8, 0))
```

## Methods

### create

```swift title="Declaration"
public static func create(gravity: Vector3 = Vector3(0, -9.8, 0)) async -> RapierPhysics
```

### addScene

```swift title="Declaration"
public func addScene(_ scene: Object3D)
```

### addMesh

```swift title="Declaration"
public func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0)
```

### removeMesh

```swift title="Declaration"
public func removeMesh(_ mesh: Mesh)
```

### setMeshPosition

```swift title="Declaration"
public func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0)
```

### setMeshVelocity

```swift title="Declaration"
public func setMeshVelocity(_ mesh: Mesh, _ velocity: Vector3, _ index: Int = 0)
```

### addHeightfield

```swift title="Declaration"
public func addHeightfield(_ mesh: Mesh, width: Int, depth: Int, heights: [CGFloat], scale: Vector3)
```

### applyImpulse

```swift title="Declaration"
public func applyImpulse(_ mesh: Mesh, _ impulse: Vector3, _ index: Int = 0)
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

