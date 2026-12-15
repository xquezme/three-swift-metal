---
title: "TSWCSMShadowNode"
sidebar_label: "TSWCSMShadowNode"
description: "Public class TSWCSMShadowNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSMShadowNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithLight:options:) public init(light: TSWDirectionalLight, options: TSWCSMShadowNodeOptions)
```

## Properties

### cascades

```swift title="Declaration"
@objc public var cascades: Int
```

### maxFar

```swift title="Declaration"
@objc public var maxFar: CGFloat
```

### mode

```swift title="Declaration"
@objc public var mode: String
```

### fade

```swift title="Declaration"
@objc public var fade: Bool
```

### breaks

```swift title="Declaration"
@objc public var breaks: [CGFloat]
```

### lightCount

```swift title="Declaration"
@objc public var lightCount: Int
```

### frustumCount

```swift title="Declaration"
@objc public var frustumCount: Int
```

## Methods

### setup

```swift title="Declaration"
@objc(setupCamera:) public func setup(camera: TSWPerspectiveCamera)
```

### updateFrustums

```swift title="Declaration"
@objc public func updateFrustums()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Nodes/TSWCSMShadowNode.swift` and module `ThreeObjC`.

