---
title: "TSWWebXRController"
sidebar_label: "TSWWebXRController"
description: "Public class TSWWebXRController in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebXRController: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### getHandSpace

```swift title="Declaration"
@objc public func getHandSpace() -> TSWWebXRControllerSpace
```

### getTargetRaySpace

```swift title="Declaration"
@objc public func getTargetRaySpace() -> TSWWebXRControllerSpace
```

### getGripSpace

```swift title="Declaration"
@objc public func getGripSpace() -> TSWWebXRControllerSpace
```

### dispatchEvent

```swift title="Declaration"
public func dispatchEvent(_ event: TSWEvent) -> TSWWebXRController
```

### connect

```swift title="Declaration"
public func connect(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController
```

### disconnect

```swift title="Declaration"
public func disconnect(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController
```

### update

```swift title="Declaration"
public func update(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

