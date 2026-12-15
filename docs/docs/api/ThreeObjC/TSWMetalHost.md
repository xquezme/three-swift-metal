---
title: "TSWMetalHost"
sidebar_label: "TSWMetalHost"
description: "An Objective-C compatible live Metal view and render host."
---

```swift title="Declaration"
public final class TSWMetalHost: NSObject
```

An Objective-C compatible live Metal view and render host.

## Initializers

### init

```swift title="Declaration"
@objc public init(frame: CGRect)
```

## Properties

### errorDescription

```swift title="Declaration"
@objc public private(set) var errorDescription: String?
```

The error that prevented host creation, if any.

### metalView

```swift title="Declaration"
@objc public var metalView: AnyObject?
```

The platform view hosting the Metal drawable, exposed as an ObjC object.

### onFrame

```swift title="Declaration"
@objc public var onFrame: ((Double) -> Void)?
```

Called once per frame with the frame timestamp.

### renderer

```swift title="Declaration"
@objc public var renderer: TSWRenderer?
```

## Methods

### setScene

```swift title="Declaration"
public func setScene(_ scene: TSWScene)
```

Sets the rendered scene.

### setCamera

```swift title="Declaration"
public func setCamera(_ camera: TSWPerspectiveCamera)
```

Sets the rendered camera.

### start

```swift title="Declaration"
@objc public func start()
```

Starts the render loop.

### stop

```swift title="Declaration"
@objc public func stop()
```

Stops the render loop.

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Releases renderer resources.

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

