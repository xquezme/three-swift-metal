---
title: "WebXRPose"
sidebar_label: "WebXRPose"
description: "A pose for an XR controller space or hand joint."
---

```swift title="Declaration"
public struct WebXRPose: Sendable, Equatable
```

A pose for an XR controller space or hand joint.

## Properties

### transform

```swift title="Declaration"
public var transform: Matrix4
```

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
public var radius: CGFloat?
```

The optional joint radius.

Defined in `Sources/ThreeObjects/XR/WebXRController.swift` and module `ThreeObjects`.

