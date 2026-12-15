---
title: "TSWFlyControls"
sidebar_label: "TSWFlyControls"
description: "Public class TSWFlyControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFlyControls: TSWObjectControls
```

## Initializers

### init

```swift title="Declaration"
public init(object: TSWObject3D, host: TSWControlsHost?)
```

## Properties

### movementSpeed

```swift title="Declaration"
@objc public var movementSpeed: CGFloat
```

### rollSpeed

```swift title="Declaration"
@objc public var rollSpeed: CGFloat
```

### dragToLook

```swift title="Declaration"
@objc public var dragToLook: Bool
```

### autoForward

```swift title="Declaration"
@objc public var autoForward: Bool
```

## Methods

### update

```swift title="Declaration"
@objc(updateDeltaTime:) public func update(_ delta: CGFloat)
```

### keyDown

```swift title="Declaration"
@objc(keyDownCode:) public func keyDown(code: String)
```

### keyUp

```swift title="Declaration"
@objc(keyUpCode:) public func keyUp(code: String)
```

Defined in `Sources/ThreeObjC/Helpers/TSWControls.swift` and module `ThreeObjC`.

