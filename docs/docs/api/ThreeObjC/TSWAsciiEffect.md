---
title: "TSWAsciiEffect"
sidebar_label: "TSWAsciiEffect"
description: "Public class TSWAsciiEffect in ThreeObjC."
---

```swift title="Declaration"
public final class TSWAsciiEffect: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:charSet:) public init(renderer: TSWOffscreenRenderer, charSet: String)
```

## Properties

### lastFrame

```swift title="Declaration"
@objc public var lastFrame: String
```

### resolution

```swift title="Declaration"
@objc public var resolution: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWAsciiEffect.swift` and module `ThreeObjC`.

