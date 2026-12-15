---
title: "TSWWebXRInputSource"
sidebar_label: "TSWWebXRInputSource"
description: "Public class TSWWebXRInputSource in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebXRInputSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(
    handedness: String,
    hasHand: Bool,
    targetRayPose: TSWWebXRPose?,
    gripPose: TSWWebXRPose?,
    jointPoses: [String: TSWWebXRPose],
    isVisibilityBlurred: Bool,
    profile: String,
    targetRayMode: String,
    hasGamepad: Bool,
)
```

## Properties

### handedness

```swift title="Declaration"
@objc public var handedness: String
```

### hasHand

```swift title="Declaration"
@objc public var hasHand: Bool
```

### targetRayPose

```swift title="Declaration"
@objc public var targetRayPose: TSWWebXRPose?
```

### gripPose

```swift title="Declaration"
@objc public var gripPose: TSWWebXRPose?
```

### jointPoses

```swift title="Declaration"
@objc public var jointPoses: [String: TSWWebXRPose]
```

### isVisibilityBlurred

```swift title="Declaration"
@objc public var isVisibilityBlurred: Bool
```

### profile

```swift title="Declaration"
@objc public var profile: String
```

### targetRayMode

```swift title="Declaration"
@objc public var targetRayMode: String
```

### hasGamepad

```swift title="Declaration"
@objc public var hasGamepad: Bool
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

