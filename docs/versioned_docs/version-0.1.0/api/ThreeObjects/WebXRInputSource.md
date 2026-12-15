---
title: "WebXRInputSource"
sidebar_label: "WebXRInputSource"
description: "A typed XR input source consumed by WebXRController."
---

```swift title="Declaration"
public struct WebXRInputSource: Sendable, Equatable
```

A typed XR input source consumed by `WebXRController`.

## Initializers

### init

```swift title="Declaration"
public init(
    handedness: String = "none",
    hasHand: Bool = false,
    targetRayPose: WebXRPose? = nil,
    gripPose: WebXRPose? = nil,
    jointPoses: [String: WebXRPose] = [:],
    isVisibilityBlurred: Bool = false
)
```

## Properties

### handedness

```swift title="Declaration"
public var handedness: String
```

The handedness label (`"left"`, `"right"`, or `"none"`).

### hasHand

```swift title="Declaration"
public var hasHand: Bool
```

Whether the source exposes hand joints.

### targetRayPose

```swift title="Declaration"
public var targetRayPose: WebXRPose?
```

The target ray pose.

### gripPose

```swift title="Declaration"
public var gripPose: WebXRPose?
```

The grip pose.

### jointPoses

```swift title="Declaration"
public var jointPoses: [String: WebXRPose]
```

Hand joint poses keyed by joint name.

### isVisibilityBlurred

```swift title="Declaration"
public var isVisibilityBlurred: Bool
```

Whether the session visibility is blurred.

Defined in `Sources/ThreeObjects/WebXRController.swift` and module `ThreeObjects`.

