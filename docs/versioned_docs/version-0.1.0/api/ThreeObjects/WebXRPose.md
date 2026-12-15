---
title: "WebXRPose"
sidebar_label: "WebXRPose"
description: "A pose for an XR controller space or hand joint."
---

```swift title="Declaration"
public struct WebXRPose: Sendable, Equatable
```

A pose for an XR controller space or hand joint.

## Initializers

### init

```swift title="Declaration"
public init(
    transform: Matrix4 = Matrix4(),
    linearVelocity: Vector3? = nil,
    angularVelocity: Vector3? = nil,
    radius: Float? = nil
)
```

## Properties

### transform

```swift title="Declaration"
public var transform: Matrix4
```

The world-space transform matrix.

### linearVelocity

```swift title="Declaration"
public var linearVelocity: Vector3?
```

The optional linear velocity.

### angularVelocity

```swift title="Declaration"
public var angularVelocity: Vector3?
```

The optional angular velocity.

### radius

```swift title="Declaration"
public var radius: Float?
```

The optional joint radius.

Defined in `Sources/ThreeObjects/WebXRController.swift` and module `ThreeObjects`.

