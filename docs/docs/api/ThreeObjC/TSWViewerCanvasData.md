---
title: "TSWViewerCanvasData"
sidebar_label: "TSWViewerCanvasData"
description: "Public class TSWViewerCanvasData in ThreeObjC."
---

```swift title="Declaration"
public class TSWViewerCanvasData: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithId:name:path:node:canvasTarget:) public init(
    id: String,
    name: String,
    path: String,
    node: AnyObject?,
    canvasTarget: TSWInspectorCanvasTarget,
)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: String
```

### name

```swift title="Declaration"
@objc public var name: String
```

### path

```swift title="Declaration"
@objc public var path: String
```

### node

```swift title="Declaration"
@objc public var node: AnyObject?
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### canvasTarget

```swift title="Declaration"
@objc public var canvasTarget: TSWInspectorCanvasTarget
```

### wrapperElement

```swift title="Declaration"
@objc public var wrapperElement: TSWInspectorElement?
```

### splitBtn

```swift title="Declaration"
@objc public var splitBtn: TSWInspectorElement?
```

### fullscreenBtn

```swift title="Declaration"
@objc public var fullscreenBtn: TSWInspectorElement?
```

### viewBtn

```swift title="Declaration"
@objc public var viewBtn: TSWInspectorElement?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

