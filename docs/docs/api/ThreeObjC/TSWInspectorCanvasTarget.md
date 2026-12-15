---
title: "TSWInspectorCanvasTarget"
sidebar_label: "TSWInspectorCanvasTarget"
description: "Public class TSWInspectorCanvasTarget in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorCanvasTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithDomElement:) public init(domElement: TSWInspectorElement)
```

## Properties

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### width

```swift title="Declaration"
@objc public var width: Double
```

### height

```swift title="Declaration"
@objc public var height: Double
```

### pixelRatio

```swift title="Declaration"
@objc public var pixelRatio: Double
```

### onResize

```swift title="Declaration"
@objc public var onResize: ((Double, Double) -> Void)?
```

### invalidateHandler

```swift title="Declaration"
@objc public var invalidateHandler: (() -> Void)?
```

### disposeHandler

```swift title="Declaration"
@objc public var disposeHandler: (() -> Void)?
```

## Methods

### setPixelRatio

```swift title="Declaration"
@objc(setPixelRatio2:) public func setPixelRatio(_ ratio: Double)
```

### setSize

```swift title="Declaration"
@objc(setSize:height:) public func setSize(_ width: Double, _ height: Double)
```

### getDrawingBufferSize

```swift title="Declaration"
@objc(getDrawingBufferSize) public func getDrawingBufferSize() -> CGSize
```

### invalidate

```swift title="Declaration"
@objc(invalidate) public func invalidate()
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

