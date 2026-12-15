---
title: "TSWEffectComposer"
sidebar_label: "TSWEffectComposer"
description: "Public class TSWEffectComposer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEffectComposer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: TSWRenderer)
```

## Properties

### errorDescription

```swift title="Declaration"
@objc public private(set) var errorDescription: String?
```

### passCount

```swift title="Declaration"
@objc public var passCount: Int
```

## Methods

### addPass

```swift title="Declaration"
@objc(addPass:) public func addPass(_ pass: TSWPass)
```

### removePass

```swift title="Declaration"
@objc(removePass:) public func removePass(_ pass: TSWPass)
```

### render

```swift title="Declaration"
@objc(renderDeltaTime:) public func render(deltaTime: CGFloat)
```

### render (2)

```swift title="Declaration"
@objc public func render()
```

### setSize

```swift title="Declaration"
@objc(sizeWidth:height:) public func setSize(width: Int, height: Int)
```

### setPixelRatio

```swift title="Declaration"
@objc(setPixelRatio:) public func setPixelRatio(_ ratio: CGFloat)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWPostprocessing.swift` and module `ThreeObjC`.

