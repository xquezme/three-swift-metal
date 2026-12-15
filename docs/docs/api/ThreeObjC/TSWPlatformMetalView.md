---
title: "TSWPlatformMetalView"
sidebar_label: "TSWPlatformMetalView"
description: "Public class TSWPlatformMetalView in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPlatformMetalView: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(frame: CGRect, device: (any MTLDevice)?)
```

### init (2)

```swift title="Declaration"
public convenience init(frame: CGRect)
```

### init (3)

```swift title="Declaration"
public init(coder: NSCoder)
```

## Properties

### metalKitView

```swift title="Declaration"
@objc public var metalKitView: MTKView
```

### view

```swift title="Declaration"
@objc public var view: AnyObject
```

### eventHandler

```swift title="Declaration"
@objc public var eventHandler: ((TSWMetalViewEvent) -> Void)?
```

### onDrawableSizeChange

```swift title="Declaration"
@objc public var onDrawableSizeChange: ((CGSize) -> Void)?
```

### onDisplayTraitsChange

```swift title="Declaration"
@objc public var onDisplayTraitsChange: ((TSWMetalDisplayTraits) -> Void)?
```

### displayTraits

```swift title="Declaration"
@objc public var displayTraits: TSWMetalDisplayTraits
```

## Methods

### refreshDisplayTraits

```swift title="Declaration"
@objc public func refreshDisplayTraits() -> TSWMetalDisplayTraits
```

Defined in `Sources/ThreeObjC/Render/TSWRenderFacades.swift` and module `ThreeObjC`.

