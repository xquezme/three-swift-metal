---
title: "TSWCSMFrustum"
sidebar_label: "TSWCSMFrustum"
description: "Public class TSWCSMFrustum in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSMFrustum: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### zNear

```swift title="Declaration"
@objc public var zNear: CGFloat
```

### zFar

```swift title="Declaration"
@objc public var zFar: CGFloat
```

### nearVertices

```swift title="Declaration"
@objc public var nearVertices: [TSWVector3]
```

### farVertices

```swift title="Declaration"
@objc public var farVertices: [TSWVector3]
```

## Methods

### setFromProjectionMatrix

```swift title="Declaration"
public func setFromProjectionMatrix(_ projectionMatrix: TSWMatrix4, maxFar: CGFloat) -> [TSWVector3]
```

### split

```swift title="Declaration"
@objc(splitBreaks:) public func split(_ breaks: [CGFloat]) -> [TSWCSMFrustum]
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades.swift` and module `ThreeObjC`.

