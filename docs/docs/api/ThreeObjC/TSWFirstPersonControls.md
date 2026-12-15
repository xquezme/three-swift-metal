---
title: "TSWFirstPersonControls"
sidebar_label: "TSWFirstPersonControls"
description: "Public class TSWFirstPersonControls in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFirstPersonControls: TSWObjectControls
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

### lookSpeed

```swift title="Declaration"
@objc public var lookSpeed: CGFloat
```

### activeLook

```swift title="Declaration"
@objc public var activeLook: Bool
```

### constrainVertical

```swift title="Declaration"
@objc public var constrainVertical: Bool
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

