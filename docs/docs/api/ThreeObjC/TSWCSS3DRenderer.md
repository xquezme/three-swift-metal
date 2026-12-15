---
title: "TSWCSS3DRenderer"
sidebar_label: "TSWCSS3DRenderer"
description: "Public class TSWCSS3DRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSS3DRenderer: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithElement:) public convenience init(element: AnyObject?)
```

## Properties

### width

```swift title="Declaration"
@objc public var width: CGFloat
```

### height

```swift title="Declaration"
@objc public var height: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(_ scene: TSWScene, _ camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Render/TSWCSS3DRenderer.swift` and module `ThreeObjC`.

