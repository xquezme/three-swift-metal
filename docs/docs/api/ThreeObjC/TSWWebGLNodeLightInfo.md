---
title: "TSWWebGLNodeLightInfo"
sidebar_label: "TSWWebGLNodeLightInfo"
description: "Public class TSWWebGLNodeLightInfo in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeLightInfo: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init?(object: TSWObject3D)
```

## Properties

### kind

```swift title="Declaration"
@objc public var kind: String
```

### object

```swift title="Declaration"
@objc public var object: TSWObject3D
```

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### groundColor

```swift title="Declaration"
@objc public var groundColor: TSWColor
```

### intensity

```swift title="Declaration"
@objc public var intensity: CGFloat
```

### position

```swift title="Declaration"
@objc public var position: TSWVector3
```

### direction

```swift title="Declaration"
@objc public var direction: TSWVector3
```

### distance

```swift title="Declaration"
@objc public var distance: CGFloat
```

### decay

```swift title="Declaration"
@objc public var decay: CGFloat
```

### angle

```swift title="Declaration"
@objc public var angle: CGFloat
```

### penumbra

```swift title="Declaration"
@objc public var penumbra: CGFloat
```

### castShadow

```swift title="Declaration"
@objc public var castShadow: Bool
```

### shadowNode

```swift title="Declaration"
@objc public var shadowNode: TSWWebGLNodeShadowNode?
```

## Methods

### refresh

```swift title="Declaration"
@objc public func refresh()
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

